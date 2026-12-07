import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'tokens.dart';

/// Typography: Libre Caslon Display for headlines, Libre Caslon Text for
/// reading, Courier Prime for evidence, labels and citations — the same
/// families the live site loads.
TextStyle display(TextStyle base) =>
    GoogleFonts.getFont('Libre Caslon Display', textStyle: base);
TextStyle serif(TextStyle base) =>
    GoogleFonts.getFont('Libre Caslon Text', textStyle: base);
TextStyle mono(TextStyle base) =>
    GoogleFonts.getFont('Courier Prime', textStyle: base);

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? TcColors.dark : TcColors.light;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.ink,
    onPrimary: c.paper,
    secondary: c.gilt,
    onSecondary: c.paper,
    error: c.fail,
    onError: c.paper,
    surface: c.paper,
    onSurface: c.ink,
    surfaceContainerLowest: c.surface,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: c.surfaceDeep,
    surfaceContainerHighest: c.surfaceDeep,
    outline: c.rule,
    outlineVariant: c.ruleSoft,
  );

  final textTheme = TextTheme(
    displayLarge: display(TextStyle(
        fontSize: 64, height: 1.05, letterSpacing: -1.2, color: c.ink)),
    displayMedium: display(TextStyle(
        fontSize: 48, height: 1.08, letterSpacing: -0.8, color: c.ink)),
    displaySmall: display(TextStyle(
        fontSize: 36, height: 1.12, letterSpacing: -0.4, color: c.ink)),
    headlineMedium: display(
        TextStyle(fontSize: 28, height: 1.2, letterSpacing: -0.2, color: c.ink)),
    headlineSmall: serif(TextStyle(
        fontSize: 22, height: 1.3, fontWeight: FontWeight.w700, color: c.ink)),
    titleLarge: serif(TextStyle(
        fontSize: 19, height: 1.35, fontWeight: FontWeight.w700, color: c.ink)),
    titleMedium: serif(TextStyle(
        fontSize: 16, height: 1.4, fontWeight: FontWeight.w700, color: c.ink)),
    bodyLarge: serif(TextStyle(fontSize: 18, height: 1.65, color: c.inkSoft)),
    bodyMedium: serif(TextStyle(fontSize: 16, height: 1.6, color: c.inkSoft)),
    bodySmall: serif(TextStyle(fontSize: 14, height: 1.55, color: c.inkFaint)),
    labelLarge: mono(TextStyle(
        fontSize: 14, letterSpacing: 0.4, fontWeight: FontWeight.w700,
        color: c.ink)),
    labelMedium: mono(TextStyle(
        fontSize: 12.5, letterSpacing: 1.4, color: c.inkSoft)),
    labelSmall: mono(TextStyle(
        fontSize: 11, letterSpacing: 1.6, color: c.inkFaint)),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.paper,
    textTheme: textTheme,
    extensions: [c],
    splashFactory: InkRipple.splashFactory,
    dividerTheme: DividerThemeData(color: c.ruleSoft, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: Space.md, vertical: 18),
      labelStyle: textTheme.labelMedium,
      floatingLabelStyle: textTheme.labelMedium?.copyWith(color: c.gilt),
      hintStyle: textTheme.bodyMedium?.copyWith(color: c.inkFaint),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c.rule),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c.rule),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c.ink, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.ink,
        foregroundColor: c.paper,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.ink,
        side: BorderSide(color: c.rule),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.ink,
        textStyle: textTheme.labelLarge,
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.ink,
        borderRadius: BorderRadius.circular(6),
      ),
      textStyle: textTheme.labelSmall?.copyWith(color: c.paper),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}
