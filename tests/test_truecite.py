import copy
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'skills/truecite/scripts'))
import review


class ReviewTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.path = Path(temp.name) / 'final.txt'
        self.path.write_text('Mabo v Queensland (No 2) [1992] HCA 23')
        self.current = review.scan(self.path)
        self.inventory = copy.deepcopy(self.current)
        self.inventory['items'][0]['citation'] = self.path.read_text()
        self.row = dict(item_id='c1', original_citation=self.path.read_text(),
                        existence_status='VERIFIED_EXISTS')
        self.run = dict(run_id='mock', results=[self.row])

    def check(self, *runs):
        return review.reconcile(self.current, self.inventory, runs)

    def test_match(self):
        self.assertEqual(self.check({'structuredContent': self.run}),
                         'SUBMITTED_IDENTITIES_MATCHED_ONLY')

    def test_changed_document(self):
        self.path.write_text(self.path.read_text() + '.')
        self.current = review.scan(self.path)
        self.assertRaises(ValueError, self.check, self.run)

    def test_missing_duplicate_or_omitted(self):
        self.assertRaises(ValueError, self.check)
        self.assertRaises(ValueError, self.check, self.run, self.run)
        self.inventory['items'].clear()
        self.assertRaises(ValueError, self.check)

    def test_conflict_unresolved_unknown(self):
        for status in ('IDENTITY_CONFLICT', 'UNRESOLVED'):
            self.row['existence_status'] = status
            self.assertEqual(self.check(self.run), 'REVIEW_REQUIRED')
        self.row['existence_status'] = 'OTHER'
        self.assertRaises(ValueError, self.check, self.run)

    def test_wrong_case(self):
        self.row['original_citation'] = 'Other [1992] HCA 23'
        self.assertRaises(ValueError, self.check, self.run)

    def test_no_cases(self):
        self.path.write_text('No authorities')
        self.current = self.inventory = review.scan(self.path)
        self.assertEqual(self.check(), 'REVIEW_REQUIRED')

    def test_notes_and_legislation(self):
        path = self.path.with_suffix('.docx')
        xml = '<w:p xmlns:w="' + review.W[1:-1] + '"><w:t>{}</w:t></w:p>'
        with zipfile.ZipFile(path, 'w') as doc:
            doc.writestr('word/document.xml', xml.format('Evidence Act 1995 (NSW) s 59'))
            doc.writestr('word/footnotes.xml', xml.format('[1992] H</w:t><w:t>CA 23'))
        self.current = self.inventory = review.scan(path)
        self.assertEqual(len(self.current['manual']), 2)
        self.row['original_citation'] = '[1992] HCA 23'
        self.assertEqual(self.check(self.run), 'REVIEW_REQUIRED')
