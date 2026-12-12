"""TrueCite Gate: verify locally, emit only checked bytes. Python 3.9+, OpenSSL 3."""
import argparse
import base64
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import time

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'skills/truecite/scripts'))
import review

POLICY = 'truecite-au/identity-only/v1'
TTL = 86400


def encode(obj):
    return json.dumps(obj, sort_keys=True, separators=(',', ':'), allow_nan=False).encode()


def signature(payload, key, sig=None):
    with tempfile.TemporaryDirectory() as tmp:
        msg = Path(tmp) / 'payload'
        msg.write_bytes(payload if isinstance(payload, bytes) else encode(payload))
        args = ['openssl', 'pkeyutl', '-rawin', '-inkey', str(key), '-in', str(msg)]
        if sig is None:
            args.append('-sign')
        else:
            path = Path(tmp) / 'signature'
            path.write_bytes(base64.b64decode(sig, validate=True))
            args.extend(['-verify', '-pubin', '-sigfile', str(path)])
        return subprocess.run(args, check=True, capture_output=True, timeout=10,
                              stdin=subprocess.DEVNULL).stdout


def binding(inventory, extension):
    return 'gate-v1:' + hashlib.sha256(encode([inventory, extension])).hexdigest()


def check_server(payload, key):
    run, = payload['runs']
    plain = dict(run)
    receipt = plain.pop('gate_receipt')
    raw = base64.b64decode(receipt['payload'], validate=True)
    review.require(isinstance(receipt['signature'], str), 'Missing server signature')
    signature(raw, key, receipt['signature'])
    signed = json.loads(raw)
    review.require(signed['policy'] == 'truecite-au/identity-receipt/v1' and
                   signed['issued'] <= time.time() < signed['expires'] <= signed['issued'] + TTL
                   and encode(plain) == encode(signed['run']) and
                   plain['metadata']['docLabel'] == binding(payload['inventory'], payload['extension']),
                   'Invalid TrueCite receipt')


def checked_bytes(document, receipt, public_key, server_key=None):
    envelope = review.load(receipt)
    payload = envelope['payload']
    review.require(isinstance(envelope['signature'], str), 'Missing signature')
    signature(payload, public_key, envelope['signature'])
    now = int(time.time())
    review.require(payload['policy'] == POLICY and payload['issued'] <= now <
                   payload['expires'] <= payload['issued'] + TTL, 'Invalid policy or time')
    if server_key or any('gate_receipt' in run for run in payload['runs']):
        review.require(server_key, 'Pinned server key required')
        check_server(payload, server_key)
    data = document.read_bytes()
    review.require(hashlib.sha256(data).hexdigest() == payload['inventory']['sha256'],
                   'Document changed')
    review.require(document.suffix.lower() == payload['extension'], 'Format changed')
    current = review.scan(document)
    status = review.reconcile(current, payload['inventory'], payload['runs'])
    review.require(status == 'SUBMITTED_IDENTITIES_MATCHED_ONLY', 'Review required')
    return data


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode', choices=['check', 'release', 'stop'])
    parser.add_argument('document', type=Path)
    parser.add_argument('receipt', type=Path)
    parser.add_argument('public_key', type=Path)
    parser.add_argument('--server-key', type=Path)
    args = parser.parse_args()
    try:
        data = checked_bytes(args.document, args.receipt, args.public_key, args.server_key)
    except Exception:
        if args.mode == 'stop':
            event = json.load(sys.stdin)
            if event.get('stop_hook_active') is True:
                print(json.dumps({'systemMessage': 'TrueCite: release remains blocked.'}))
            else:
                print(json.dumps({'decision': 'block', 'reason':
                      'TrueCite: no valid matching receipt. Do not deliver. Request trusted '
                      'verification or report blocked status. Never sign or edit receipts.'}))
            return 0
        print('BLOCKED: missing, invalid, expired, changed or pending review', file=sys.stderr)
        return 2
    if args.mode == 'release':
        sys.stdout.buffer.write(data)
    elif args.mode == 'check':
        print('SUBMITTED_IDENTITIES_MATCHED_ONLY')
    return 0


if __name__ == '__main__':
    sys.exit(main())
