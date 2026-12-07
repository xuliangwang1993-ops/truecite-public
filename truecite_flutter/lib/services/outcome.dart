// Plain-language outcomes — a direct port of the live site's
// /js/try-outcome.mjs. UI/copy only: no claim beyond the service's own
// existence_status / reason_codes / message fields.

enum OutcomeTone { pass, fail, pending }

class PlainOutcome {
  const PlainOutcome({
    required this.headline,
    required this.evidence,
    required this.tone,
    this.correctCitation,
    this.errorCode,
  });

  final String headline;
  final String evidence;
  final OutcomeTone tone;
  final String? correctCitation;
  final String? errorCode;
}

abstract final class OutcomeCopy {
  static const verified = 'Verified';
  static const nameConflict = 'Case name conflicts with the authoritative record';
  static const existsCiteWrong = 'Case exists, but the citation could not be checked';
  static const citeConflict = 'Name matches — citation conflicts';
  static const nameAmbiguous =
      'Name matches more than one judgment — add the correct citation';
  static const nameNotHeld =
      "Citation not recognised, and the case name was not found in the sources we hold (this is not a finding the case doesn't exist)";
  static const correctCitation = 'Correct citation';
  static const candidates = 'Possible citations';
  static const noAuthoritative =
      "Not found in official sources (this is not a finding the case doesn't exist)";
  static const sourceUnavailable =
      'Source temporarily unavailable — try again shortly';
  static const unsupported = 'Citation format not recognised — check and try again';
  static const malformed =
      'The request was not valid — check the citation and try again';
  static const unresolved = 'Not confirmed';
  static const featureOff =
      'Live guest checks are being switched on. Sign in to run a check now, or read the stored demonstrations below.';
}

String _str(Object? v) => v is String ? v.trim() : '';

List<String> _codes(Map<String, dynamic> item) {
  final raw = item['reason_codes'];
  return raw is List ? raw.whereType<String>().toList() : const [];
}

PlainOutcome plainOutcome(Map<String, dynamic> item) {
  final status = _str(item['existence_status']);
  final codes = _codes(item);
  bool has(String c) => codes.contains(c);
  final apiMessage = _str(item['message']);
  final explanation = _str(item['explanation']);
  final evidence = explanation.isNotEmpty ? explanation : apiMessage;
  final correct = _str(item['correct_citation']);

  String withCorrect(String text) {
    if (correct.isEmpty) return text;
    return '${OutcomeCopy.correctCitation}: $correct${text.isNotEmpty ? ' — $text' : ''}';
  }

  if (status == 'VERIFIED_EXISTS') {
    if (correct.isNotEmpty ||
        has('CITATION_UNPARSED') ||
        has('CITATION_NOT_COMPARED')) {
      return PlainOutcome(
        headline: OutcomeCopy.existsCiteWrong,
        evidence: withCorrect(evidence),
        tone: OutcomeTone.pass,
        correctCitation: correct.isEmpty ? null : correct,
      );
    }
    return PlainOutcome(
        headline: OutcomeCopy.verified,
        evidence: evidence,
        tone: OutcomeTone.pass);
  }
  if (status == 'IDENTITY_CONFLICT' &&
      (correct.isNotEmpty || has('CITATION_CONFLICT'))) {
    return PlainOutcome(
      headline: OutcomeCopy.citeConflict,
      evidence: withCorrect(evidence),
      tone: OutcomeTone.fail,
      correctCitation: correct.isEmpty ? null : correct,
    );
  }
  if (status == 'IDENTITY_CONFLICT' ||
      has('NAME_CONFLICT') ||
      has('IDENTITY_CONFLICT')) {
    return PlainOutcome(
        headline: OutcomeCopy.nameConflict,
        evidence: evidence,
        tone: OutcomeTone.fail);
  }
  if (has('NAME_AMBIGUOUS')) {
    final raw = item['candidate_citations'];
    final list = raw is List ? raw.whereType<String>().toList() : <String>[];
    final prefix =
        list.isEmpty ? '' : '${OutcomeCopy.candidates}: ${list.join('; ')}';
    return PlainOutcome(
      headline: OutcomeCopy.nameAmbiguous,
      evidence: prefix.isNotEmpty
          ? prefix + (evidence.isNotEmpty ? ' — $evidence' : '')
          : evidence,
      tone: OutcomeTone.pending,
    );
  }
  if (has('NAME_NOT_HELD')) {
    return PlainOutcome(
        headline: OutcomeCopy.nameNotHeld,
        evidence: evidence,
        tone: OutcomeTone.pending);
  }
  if (has('SOURCE_UNAVAILABLE') || status == 'SOURCE_UNAVAILABLE') {
    return PlainOutcome(
        headline: OutcomeCopy.sourceUnavailable,
        evidence: evidence,
        tone: OutcomeTone.pending);
  }
  if (has('UNSUPPORTED_CITATION') || status == 'UNSUPPORTED_CITATION') {
    return PlainOutcome(
        headline: OutcomeCopy.unsupported,
        evidence: evidence,
        tone: OutcomeTone.fail);
  }
  if (has('MALFORMED') || status == 'MALFORMED') {
    return PlainOutcome(
        headline: OutcomeCopy.malformed,
        evidence: evidence,
        tone: OutcomeTone.fail);
  }
  if (has('NO_AUTHORITATIVE_RESULT') ||
      has('OFFICIAL_SEARCH_INDEX_NO_MATCH') ||
      has('OUTSIDE_COVERAGE') ||
      status == 'NO_AUTHORITATIVE_RESULT' ||
      status == 'OUTSIDE_COVERAGE') {
    return PlainOutcome(
        headline: OutcomeCopy.noAuthoritative,
        evidence: evidence,
        tone: OutcomeTone.pending);
  }
  if (status == 'UNRESOLVED' || status.isEmpty) {
    if (apiMessage.isNotEmpty &&
        RegExp('does not exist', caseSensitive: false).hasMatch(apiMessage)) {
      return PlainOutcome(
          headline: OutcomeCopy.noAuthoritative,
          evidence: apiMessage,
          tone: OutcomeTone.pending);
    }
    return PlainOutcome(
        headline: OutcomeCopy.unresolved,
        evidence: evidence,
        tone: OutcomeTone.pending);
  }
  return PlainOutcome(
      headline: status, evidence: evidence, tone: OutcomeTone.pending);
}

PlainOutcome plainError(Map<String, dynamic> body) {
  final code = _str(body['error_code']);
  final message = _str(body['message']);
  final distinct = message.isNotEmpty && message != code;
  switch (code) {
    case 'MALFORMED_REQUEST':
      return PlainOutcome(
          headline: OutcomeCopy.malformed,
          evidence: distinct ? message : OutcomeCopy.malformed,
          tone: OutcomeTone.fail,
          errorCode: code);
    case 'UNSUPPORTED_CITATION':
    case 'UNSUPPORTED_FIELD':
      return PlainOutcome(
          headline: OutcomeCopy.unsupported,
          evidence: distinct ? message : OutcomeCopy.unsupported,
          tone: OutcomeTone.fail,
          errorCode: code);
    case 'UNKNOWN_JURISDICTION':
      return PlainOutcome(
          headline: OutcomeCopy.unsupported,
          evidence: distinct ? message : code,
          tone: OutcomeTone.fail,
          errorCode: code);
    case 'CITATION_TOO_LARGE':
      return PlainOutcome(
          headline: OutcomeCopy.malformed,
          evidence: distinct ? message : code,
          tone: OutcomeTone.fail,
          errorCode: code);
  }
  if (distinct) {
    return PlainOutcome(
        headline: message, evidence: code, tone: OutcomeTone.fail, errorCode: code);
  }
  return PlainOutcome(
      headline: code.isNotEmpty ? code : OutcomeCopy.unresolved,
      evidence: message,
      tone: OutcomeTone.fail,
      errorCode: code);
}

bool isFeatureOffStatus(int httpStatus) =>
    httpStatus == 404 || httpStatus == 501 || httpStatus == 503;

/// Evidence label for the details panel (port of evidenceLabel()).
String evidenceLabel(Map<String, dynamic> item) {
  final basis = _str(item['evidence_basis']);
  final state = _str(item['source_state']);
  final status = _str(item['existence_status']);
  if (basis == 'official_listing' || state == 'OFFICIAL_LISTING_AS_OF') {
    return 'Official listing';
  }
  if (basis == 'publisher_record' || state == 'PUBLISHER_RECORD_AS_OF') {
    return 'Publisher record';
  }
  if (basis == 'located_public_record' || state == 'PUBLIC_RECORD_AS_OBSERVED') {
    return 'Located public record (source page fetched)';
  }
  if (basis == 'search_reference' || state == 'SEARCH_REFERENCE_OBSERVED') {
    final label = _str(item['source_label']);
    return 'Search reference at ${label.isNotEmpty ? label : 'a named legal source'} (page not opened; not an official listing)';
  }
  if (basis == 'official_search_index' ||
      state == 'OFFICIAL_SEARCH_INDEX_OBSERVED') {
    if (status == 'VERIFIED_EXISTS') {
      return 'Official search-index record (source page not fetched)';
    }
    if (status == 'IDENTITY_CONFLICT') {
      return 'Official search-index reference (identity conflict; source page not fetched)';
    }
    return 'Official search-index reference (unresolved; source page not fetched)';
  }
  return 'None recorded';
}
