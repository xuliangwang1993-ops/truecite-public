import 'package:flutter/material.dart';

/// TrueCite design tokens, taken from the live site's CSS custom properties
/// (truecite.com.au): ink on paper, with gilt kept for the one distinctive
/// mark — the interpunct in True·Cite.
@immutable
class TcColors extends ThemeExtension<TcColors> {
  const TcColors({
    required this.paper,
    required this.surface,
    required this.surfaceDeep,
    required this.ink,
    required this.inkSoft,
    required this.inkFaint,
    required this.gilt,
    required this.rule,
    required this.ruleSoft,
    required this.pass,
    required this.fail,
    required this.pending,
  });

  final Color paper;
  final Color surface;
  final Color surfaceDeep;
  final Color ink;
  final Color inkSoft;
  final Color inkFaint;
  final Color gilt;
  final Color rule;
  final Color ruleSoft;
  final Color pass;
  final Color fail;
  final Color pending;

  static const light = TcColors(
    paper: Color(0xFFECE7DB),
    surface: Color(0xFFF6F2E8),
    surfaceDeep: Color(0xFFE3DCCB),
    ink: Color(0xFF14213D),
    inkSoft: Color(0xFF46516B),
    inkFaint: Color(0xFF7C8399),
    gilt: Color(0xFF9E8445),
    rule: Color(0xFFB7AC92),
    ruleSoft: Color(0xFFD3CBB6),
    pass: Color(0xFF2F5D4B),
    fail: Color(0xFF7A1F2B),
    pending: Color(0xFF9A7420),
  );

  static const dark = TcColors(
    paper: Color(0xFF0F1A2B),
    surface: Color(0xFF16233A),
    surfaceDeep: Color(0xFF0B1422),
    ink: Color(0xFFEDE6D6),
    inkSoft: Color(0xFFBDB5A3),
    inkFaint: Color(0xFF8A8A96),
    gilt: Color(0xFFC9A75A),
    rule: Color(0xFF3C4B69),
    ruleSoft: Color(0xFF2A374F),
    pass: Color(0xFF8CC5A6),
    fail: Color(0xFFE4949C),
    pending: Color(0xFFDDB865),
  );

  @override
  TcColors copyWith({
    Color? paper,
    Color? surface,
    Color? surfaceDeep,
    Color? ink,
    Color? inkSoft,
    Color? inkFaint,
    Color? gilt,
    Color? rule,
    Color? ruleSoft,
    Color? pass,
    Color? fail,
    Color? pending,
  }) {
    return TcColors(
      paper: paper ?? this.paper,
      surface: surface ?? this.surface,
      surfaceDeep: surfaceDeep ?? this.surfaceDeep,
      ink: ink ?? this.ink,
      inkSoft: inkSoft ?? this.inkSoft,
      inkFaint: inkFaint ?? this.inkFaint,
      gilt: gilt ?? this.gilt,
      rule: rule ?? this.rule,
      ruleSoft: ruleSoft ?? this.ruleSoft,
      pass: pass ?? this.pass,
      fail: fail ?? this.fail,
      pending: pending ?? this.pending,
    );
  }

  @override
  TcColors lerp(ThemeExtension<TcColors>? other, double t) {
    if (other is! TcColors) return this;
    return TcColors(
      paper: Color.lerp(paper, other.paper, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceDeep: Color.lerp(surfaceDeep, other.surfaceDeep, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSoft: Color.lerp(inkSoft, other.inkSoft, t)!,
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      gilt: Color.lerp(gilt, other.gilt, t)!,
      rule: Color.lerp(rule, other.rule, t)!,
      ruleSoft: Color.lerp(ruleSoft, other.ruleSoft, t)!,
      pass: Color.lerp(pass, other.pass, t)!,
      fail: Color.lerp(fail, other.fail, t)!,
      pending: Color.lerp(pending, other.pending, t)!,
    );
  }
}

/// 4-pt spacing scale.
abstract final class Space {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 40;
  static const double xxl = 64;
  static const double section = 112;
}

/// Layout widths and breakpoints.
abstract final class Layout {
  static const double maxContent = 1120;
  static const double maxProse = 680;
  static const double tablet = 720;
  static const double desktop = 1024;
}

/// Motion durations and curves — restrained, never decorative.
abstract final class Motion {
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration base = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 560);
  static const Curve ease = Curves.easeOutCubic;
}

extension TcThemeX on BuildContext {
  TcColors get tc => Theme.of(this).extension<TcColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
  bool get isWide => MediaQuery.sizeOf(this).width >= Layout.desktop;
  bool get isTablet => MediaQuery.sizeOf(this).width >= Layout.tablet;
}
