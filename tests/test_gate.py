import datetime
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1] / 'gate'
sys.path.insert(0, str(ROOT))
import issuer
import gate


class GateTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.doc, self.receipt, self.private, self.public = [Path(tmp.name) / name for name
            in ['final.txt', 'receipt.json', 'private.pem', 'public.pem']]
        subprocess.run(['openssl', 'genpkey', '-algorithm', 'ED25519', '-out', self.private], check=True)
        subprocess.run(['openssl', 'pkey', '-in', self.private, '-pubout', '-out', self.public], check=True)
        self.doc.write_text('[1992] HCA 23')
        self.inv = gate.review.scan(self.doc)
        self.reply = dict(run_id='offline', metadata=dict(scope='citation_identity_only',
            content_checks_performed=False, checked_at=datetime.datetime.now(datetime.timezone.utc).isoformat()),
            results=[dict(item_id='c1', original_citation=self.doc.read_text(), existence_status='VERIFIED_EXISTS')])
        stub = patch.object(issuer, 'verify', return_value=self.reply)
        self.api = stub.start()
        self.addCleanup(stub.stop)
        self.envelope = self.issue()
        self.receipt.write_bytes(gate.encode(self.envelope))

    def issue(self):
        return issuer.issue(self.doc, self.inv, self.private, 'offline')

    def cli(self, mode='release', event=b'{}'):
        return subprocess.run([sys.executable, '-I', ROOT / 'gate.py', mode, self.doc,
                               self.receipt, self.public], input=event, capture_output=True)

    def blocked(self):
        result = self.cli()
        self.assertEqual((result.returncode, result.stdout), (2, b''))

    def test_release_and_change(self):
        self.assertEqual(self.cli().stdout, self.doc.read_bytes())
        self.doc.write_text('Changed')
        self.blocked()

    def test_tampering(self):
        self.envelope['payload']['runs'][0]['run_id'] = 'modified'
        self.receipt.write_bytes(gate.encode(self.envelope))
        self.blocked()

    def test_expired(self):
        with patch.object(gate.time, 'time', return_value=self.envelope['payload']['expires']):
            self.assertRaises(ValueError, gate.checked_bytes, self.doc, self.receipt, self.public)

    def test_stop(self):
        self.receipt.unlink()
        self.assertEqual(json.loads(self.cli('stop').stdout)['decision'], 'block')
        self.assertNotIn('decision', json.loads(self.cli('stop', b'{"stop_hook_active":true}').stdout))
        self.blocked()

    def test_api_error(self):
        self.api.side_effect = TimeoutError
        self.assertRaises(TimeoutError, self.issue)

    def test_legislation_not_sent(self):
        self.doc.write_text('Evidence Act 1995 (NSW) s 59')
        self.inv = gate.review.scan(self.doc)
        self.api.reset_mock()
        self.assertRaises(ValueError, self.issue)
        self.api.assert_not_called()

    def test_unresolved(self):
        self.reply['results'][0]['existence_status'] = 'UNRESOLVED'
        with patch('builtins.print'):
            self.assertRaises(ValueError, self.issue)

    def test_server_pin_rejects_operator_only(self):
        self.assertRaises(KeyError, gate.checked_bytes, self.doc, self.receipt, self.public, self.public)

    def test_server_receipt_binding(self):
        import base64
        import time
        now = int(time.time())
        self.reply['metadata']['docLabel'] = gate.binding(self.inv, '.txt')
        raw = json.dumps(dict(policy='truecite-au/identity-receipt/v1', issued=now,
                              expires=now+3600, run=self.reply)).encode()
        self.reply['gate_receipt'] = dict(payload=base64.b64encode(raw).decode(),
            signature=base64.b64encode(gate.signature(raw, self.private)).decode())
        receipt = issuer.issue(self.doc, self.inv, self.private, 'offline', self.public)
        self.receipt.write_bytes(gate.encode(receipt))
        self.assertEqual(gate.checked_bytes(self.doc, self.receipt, self.public, self.public),
                         self.doc.read_bytes())
        self.blocked()  # no server pin configured
        self.reply['results'][0]['message'] = 'edited'
        self.assertRaises(ValueError, issuer.issue, self.doc, self.inv, self.private, 'offline', self.public)
