"""Offline inventory and reconciliation. No network access or model calls."""
import argparse
import hashlib
import io
import json
import re
import sys
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

CASE = re.compile(r'\[(?:18|19|20)\d{2}\]\s*[A-Z][A-Z0-9]{1,15}\s+\d+\b')
LAW = re.compile(r'\b(?:Act|Regulations?|Rules|Ordinance|Code)\s+\d{4}\b|'
                 r'\b(?:ss?|sections?|regs?|rr?|cll?|sch)\.?\s*\d+\w*(?:\(\w+\))*', re.I)
PART = re.compile(r'word/(?:document|footnotes|endnotes|header\d+|footer\d+)\.xml')
W = '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}'


def require(condition, message):
    if not condition:
        raise ValueError(message)


def paragraphs(data, ext):
    if ext in ('.txt', '.md'):
        for n, line in enumerate(data.decode('utf-8-sig').splitlines(), 1):
            yield f'line:{n}', line
        return
    require(ext == '.docx', 'Use DOCX, TXT or Markdown')
    with zipfile.ZipFile(io.BytesIO(data)) as z:
        parts = [p for p in z.infolist() if PART.fullmatch(p.filename)]
        require('word/document.xml' in z.namelist(), 'Missing main document')
        require(sum(p.file_size for p in parts) <= 32 * 1024**2, 'DOCX XML too large')
        for part in parts:
            root = ET.fromstring(z.read(part))
            for n, p in enumerate(root.iter(W + 'p'), 1):
                text = ''.join((t.text or '') if t.tag == W + 't' else ' '
                               for t in p.iter() if t.tag in (W+'t', W+'br', W+'tab'))
                yield f'{part.filename}:{n}', text


def scan(path):
    data = path.read_bytes()
    items, manual = [], []
    for loc, text in paragraphs(data, path.suffix.lower()):
        for hit in CASE.finditer(text):
            items.append(dict(item_id=f'c{len(items)+1}', citation=hit.group(), location=loc))
        for hit in LAW.finditer(text):
            manual.append(dict(fragment=hit.group(), location=loc))
    return dict(sha256=hashlib.sha256(data).hexdigest(), items=items, manual=manual)


def reconcile(current, inventory, runs):
    require(current['sha256'] == inventory['sha256'], 'Document changed; rescan')
    expected = {}
    for item in inventory['items']:
        key, value = item['item_id'], item['citation']
        require(isinstance(key, str) and key.strip() and key not in expected,
                'Invalid or duplicate inventory ID')
        require(isinstance(value, str) and value.strip(), 'Empty citation')
        expected[key] = value
    for hit in current['items']:
        require(expected.get(hit['item_id'], '').endswith(hit['citation']),
                'Detected citation omitted or changed')
    manual = inventory['manual']
    require(isinstance(manual, list) and all(x in manual for x in current['manual']),
            'Missing manual review entries')
    seen = set()
    review = bool(manual) or not expected
    for raw in runs:
        require(not raw.get('isError'), 'Tool error')
        run = raw.get('structuredContent', raw)
        require(run['run_id'] and run['results'], 'Empty verification run')
        for row in run['results']:
            key = row['item_id']
            require(key in expected and key not in seen, 'Unexpected or repeated result')
            require(row['original_citation'] == expected[key], 'Submitted citation mismatch')
            seen.add(key)
            status = row['existence_status']
            require(status in ('VERIFIED_EXISTS', 'IDENTITY_CONFLICT', 'UNRESOLVED'),
                    'Unrecognised finding')
            review |= status != 'VERIFIED_EXISTS'
    require(seen == set(expected), 'Missing results')
    return 'REVIEW_REQUIRED' if review else 'SUBMITTED_IDENTITIES_MATCHED_ONLY'


def load(path):
    return json.loads(path.read_text(encoding='utf-8'))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest='command', required=True)
    commands.add_parser('scan').add_argument('document', type=Path)
    check = commands.add_parser('reconcile')
    check.add_argument('document', type=Path)
    check.add_argument('inventory', type=Path)
    check.add_argument('runs', type=Path, nargs='*')
    args = parser.parse_args()
    try:
        current = scan(args.document)
        if args.command == 'scan':
            print(json.dumps(current, indent=2, ensure_ascii=False))
            return 0
        result = reconcile(current, load(args.inventory), map(load, args.runs))
        print(result)
        return int(result == 'REVIEW_REQUIRED')
    except (OSError, ValueError, KeyError, TypeError, AttributeError, RuntimeError,
            zipfile.BadZipFile, ET.ParseError) as error:
        print('INCOMPLETE:', error, file=sys.stderr)
        return 2


if __name__ == '__main__':
    sys.exit(main())
