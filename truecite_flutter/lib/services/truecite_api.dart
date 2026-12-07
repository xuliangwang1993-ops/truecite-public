import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Thin client for the public guest endpoints used by the live Try page.
///
/// Base URL: `--dart-define=TRUECITE_API_BASE=...`. When the app is served
/// from truecite.com.au itself it calls same-origin; otherwise it defaults to
/// https://truecite.com.au (a browser on another origin needs the service to
/// allow CORS — see README).
class TrueCiteApi {
  TrueCiteApi({http.Client? client, String? base})
      : _client = client ?? http.Client(),
        base = base ?? _defaultBase();

  final http.Client _client;
  final String base;

  static String _defaultBase() {
    const fromEnv = String.fromEnvironment('TRUECITE_API_BASE');
    if (fromEnv.isNotEmpty) return fromEnv;
    if (kIsWeb && Uri.base.host.endsWith('truecite.com.au')) {
      return Uri.base.origin;
    }
    return 'https://truecite.com.au';
  }

  Uri _u(String path) => Uri.parse('$base$path');

  Future<List<Jurisdiction>> jurisdictions() async {
    final r = await _client.get(_u('/api/jurisdictions'));
    if (r.statusCode != 200) throw ApiUnavailable(r.statusCode);
    final data = jsonDecode(r.body) as Map<String, dynamic>;
    final list = (data['jurisdictions'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Jurisdiction.fromJson)
        .toList();
    final suggested = data['suggested'] as String?;
    return [
      for (final j in list) j.copyWith(suggested: j.code == suggested),
    ];
  }

  /// POST /api/try — one citation, optional case name.
  Future<TryResponse> tryCitation({
    required String citation,
    String caseName = '',
    String? jurisdiction,
  }) async {
    final rnd = Random().nextInt(0x7fffffff).toRadixString(16);
    final key = 'try-$rnd${DateTime.now().millisecondsSinceEpoch.toRadixString(16)}';
    final r = await _client.post(
      _u('/api/try'),
      headers: {'Content-Type': 'application/json', 'Idempotency-Key': key},
      body: jsonEncode({
        'citation': citation,
        'case_name': caseName,
        if (jurisdiction != null) 'jurisdiction': jurisdiction,
      }),
    );
    Map<String, dynamic>? body;
    try {
      final decoded = jsonDecode(r.body);
      if (decoded is Map<String, dynamic>) body = decoded;
    } catch (_) {
      body = null;
    }
    return TryResponse(r.statusCode, body);
  }

  /// GET /api/demo — stored demonstration runs (used when live guest
  /// checks are switched off).
  Future<Map<String, dynamic>> demo() async {
    final r = await _client.get(_u('/api/demo'));
    if (r.statusCode != 200) throw ApiUnavailable(r.statusCode);
    return jsonDecode(r.body) as Map<String, dynamic>;
  }
}

class ApiUnavailable implements Exception {
  const ApiUnavailable(this.status);
  final int status;
  @override
  String toString() => 'ApiUnavailable($status)';
}

class TryResponse {
  const TryResponse(this.status, this.body);
  final int status;
  final Map<String, dynamic>? body;

  bool get ok => status >= 200 && status < 300;

  Map<String, dynamic> get firstResult {
    final results = body?['results'];
    if (results is List && results.isNotEmpty && results.first is Map) {
      return Map<String, dynamic>.from(results.first as Map);
    }
    return const {};
  }

  String get requestHash {
    final meta = body?['metadata'];
    if (meta is Map && meta['request_hash'] is String) {
      return meta['request_hash'] as String;
    }
    return '';
  }
}

class Jurisdiction {
  const Jurisdiction({
    required this.code,
    required this.name,
    required this.live,
    this.suggested = false,
  });

  factory Jurisdiction.fromJson(Map<String, dynamic> j) => Jurisdiction(
        code: j['code'] as String? ?? '',
        name: j['name'] as String? ?? '',
        live: j['status'] == 'live',
      );

  final String code;
  final String name;
  final bool live;
  final bool suggested;

  Jurisdiction copyWith({bool? suggested}) => Jurisdiction(
        code: code,
        name: name,
        live: live,
        suggested: suggested ?? this.suggested,
      );

  /// Shown until /api/jurisdictions loads (or if it can't be reached);
  /// mirrors the list the live service returned on 7 Dec 2026.
  static const fallback = <Jurisdiction>[
    Jurisdiction(code: 'au', name: 'Australia', live: true, suggested: true),
    Jurisdiction(code: 'ca', name: 'Canada', live: true),
    Jurisdiction(code: 'hk', name: 'Hong Kong SAR', live: true),
    Jurisdiction(
        code: 'in', name: 'India — Supreme Court citations only', live: true),
    Jurisdiction(code: 'ie', name: 'Ireland', live: true),
    Jurisdiction(code: 'nz', name: 'New Zealand', live: true),
    Jurisdiction(code: 'sg', name: 'Singapore', live: true),
    Jurisdiction(code: 'za', name: 'South Africa', live: true),
    Jurisdiction(code: 'uk', name: 'United Kingdom', live: true),
  ];
}
