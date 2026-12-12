"""Run only on a trusted operator's host. Never accept agent-supplied findings."""
import argparse
import base64
import hashlib
import http.client
import json
import os
from pathlib import Path
import sys
import time
import uuid

sys.path.insert(0, str(Path(__file__).resolve().parent))
from gate import POLICY, TTL, encode, review, signature, binding, check_server


def verify(items, request_id, label=None):
    conn = http.client.HTTPSConnection('truecite.com.au', timeout=45)
    try:
        body = {'items': items}
        if label:
            body['docLabel'] = label
        conn.request('POST', '/api/v2/verify', encode(body), {
            **({'X-TrueCite-Gate': 'v1'} if label else {}),
            'Content-Type': 'application/json', 'Idempotency-Key': request_id,
            'Authorization': 'Bearer ' + os.environ['TRUECITE_API_KEY']})
        response = conn.getresponse()
        review.require(response.status == 200, 'Verification unavailable')
        return json.loads(response.read())
    finally:
        conn.close()


def issue(document, inventory, private_key, request_id, server_key=None):
    current = review.scan(document)
    items = [{'item_id': x['item_id'], 'citation': x['citation']} for x in inventory['items']]
    review.require(current['sha256'] == inventory['sha256'] and not current['manual']
                   and inventory['manual'] == [], 'Changed document or manual review required')
    review.require(0 < len(items) <= 100 and len({i['item_id'] for i in items}) == len(items),
                   'Invalid batch')
    for item in items:
        text = item['citation']
        review.require(isinstance(text, str) and text.strip() and len(text.encode()) <= 2048
                       and not any(c in text for c in '\r\n'), 'Invalid citation')
    expected = {i['item_id']: i['citation'] for i in items}
    for hit in current['items']:
        review.require(expected.get(hit['item_id'], '').endswith(hit['citation']), 'Scan mismatch')
    now = int(time.time())
    label = binding(inventory, document.suffix.lower()) if server_key else None
    run = verify(items, request_id, label)
    review.require(run['metadata']['scope'] == 'citation_identity_only' and
                   run['metadata']['content_checks_performed'] is False, 'Wrong scope')
    from datetime import datetime
    observed = datetime.fromisoformat(run['metadata']['checked_at'].replace('Z', '+00:00'))
    review.require(observed.tzinfo and abs(observed.timestamp() - now) <= 300, 'Stale response')
    status = review.reconcile(current, inventory, [run])
    if status != 'SUBMITTED_IDENTITIES_MATCHED_ONLY':
        print(json.dumps({'unsigned_review': run}))
        raise ValueError('Review required')
    payload = dict(policy=POLICY, issued=now, expires=now + TTL, inventory=inventory,
                   extension=document.suffix.lower(), runs=[run])
    if server_key:
        check_server(payload, server_key)
    return dict(payload=payload, signature=base64.b64encode(signature(payload, private_key)).decode())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('document', type=Path)
    parser.add_argument('inventory', type=Path)
    parser.add_argument('private_key', type=Path)
    parser.add_argument('--approved-inventory-sha256', required=True)
    parser.add_argument('--request-id', type=uuid.UUID, required=True)
    parser.add_argument('--server-key', type=Path)
    args = parser.parse_args()
    try:
        raw = args.inventory.read_bytes()
        review.require(hashlib.sha256(raw).hexdigest() == args.approved_inventory_sha256,
                       'Not the approved inventory')
        print(encode(issue(args.document, json.loads(raw), args.private_key,
                           str(args.request_id), args.server_key)).decode())
    except Exception:
        print('BLOCKED: no receipt issued. Inspect inventory, review results or service.',
              file=sys.stderr)
        return 2
    return 0


if __name__ == '__main__':
    sys.exit(main())
