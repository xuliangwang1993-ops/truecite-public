import 'package:flutter_test/flutter_test.dart';
import 'package:truecite_flutter/services/outcome.dart';

void main() {
  group('plainOutcome (port of /js/try-outcome.mjs)', () {
    test('verified', () {
      final o = plainOutcome({'existence_status': 'VERIFIED_EXISTS'});
      expect(o.headline, OutcomeCopy.verified);
      expect(o.tone, OutcomeTone.pass);
    });

    test('verified by name with a correct citation', () {
      final o = plainOutcome({
        'existence_status': 'VERIFIED_EXISTS',
        'correct_citation': '[1992] HCA 23',
      });
      expect(o.headline, OutcomeCopy.existsCiteWrong);
      expect(o.evidence, startsWith('Correct citation: [1992] HCA 23'));
    });

    test('citation conflict', () {
      final o = plainOutcome({
        'existence_status': 'IDENTITY_CONFLICT',
        'reason_codes': ['CITATION_CONFLICT'],
      });
      expect(o.headline, OutcomeCopy.citeConflict);
      expect(o.tone, OutcomeTone.fail);
    });

    test('name ambiguous lists candidates', () {
      final o = plainOutcome({
        'existence_status': 'UNRESOLVED',
        'reason_codes': ['NAME_AMBIGUOUS'],
        'candidate_citations': ['A', 'B'],
      });
      expect(o.headline, OutcomeCopy.nameAmbiguous);
      expect(o.evidence, 'Possible citations: A; B');
    });

    test('outside coverage is never a finding of non-existence', () {
      final o = plainOutcome({'existence_status': 'OUTSIDE_COVERAGE'});
      expect(o.headline, OutcomeCopy.noAuthoritative);
      expect(o.tone, OutcomeTone.pending);
    });

    test('empty item is unresolved', () {
      expect(plainOutcome({}).headline, OutcomeCopy.unresolved);
    });
  });

  test('plainError maps malformed requests', () {
    final o = plainError({'error_code': 'MALFORMED_REQUEST'});
    expect(o.headline, OutcomeCopy.malformed);
    expect(o.errorCode, 'MALFORMED_REQUEST');
  });

  test('feature-off statuses', () {
    expect(isFeatureOffStatus(503), isTrue);
    expect(isFeatureOffStatus(400), isFalse);
  });
}
