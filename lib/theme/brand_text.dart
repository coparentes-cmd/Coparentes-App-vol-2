import 'package:flutter/material.dart';

/// Brand type scale (guidelines §5). Unused by screens until later stages.
///
/// Newsreader is bundled as a variable font with `opsz` + `wght` so optical
/// size tracks the intended phone size (clamped to 6..72 per the family).
abstract final class BrandText {
  static const String serif = 'Newsreader';
  static const String sans = 'HankenGrotesk';

  static const String polishDiacriticsSample = 'ąćęłńóśźż ĄĆĘŁŃÓŚŹŻ';

  /// Settlement balance — Newsreader 500, ~89 px.
  static TextStyle get displayXl => _newsreader(
        weight: 500,
        size: 89,
        height: 0.9,
        letterSpacingEm: -0.045,
        tabular: true,
      );

  /// Dashboard heading — Newsreader 600, ~41 px.
  static TextStyle get display => _newsreader(
        weight: 600,
        size: 41,
        height: 1.02,
        letterSpacingPx: -0.6,
      );

  /// Screen title — Newsreader 500, 40 px.
  static TextStyle get h1 => _newsreader(
        weight: 500,
        size: 40,
        height: 1.0,
        letterSpacingEm: -0.01,
      );

  /// Section title — Newsreader 500, 30 px.
  static TextStyle get h2 => _newsreader(
        weight: 500,
        size: 30,
        height: 1.05,
        letterSpacingEm: -0.01,
      );

  /// Monthly total — Newsreader 500, 54 px.
  static TextStyle get amountL => _newsreader(
        weight: 500,
        size: 54,
        height: 1.0,
        letterSpacingEm: -0.03,
        tabular: true,
      );

  /// Date group header — Newsreader 400, 30 px.
  static TextStyle get dateL => _newsreader(
        weight: 400,
        size: 30,
        height: 1.0,
        letterSpacingEm: -0.01,
      );

  /// Dashboard menu item — Newsreader 600, ~26 px.
  static TextStyle get navItem => _newsreader(
        weight: 600,
        size: 26,
        height: 1.1,
      );

  /// Editorial list title — Newsreader 500, 19 px.
  static TextStyle get item => _newsreader(
        weight: 500,
        size: 19,
        height: 1.2,
      );

  /// Body — Hanken 400, 15 px.
  static TextStyle get body => _hanken(
        weight: 400,
        size: 15,
        height: 1.45,
      );

  /// Non-editorial list title — Hanken 600, 15 px.
  static TextStyle get bodyStrong => _hanken(
        weight: 600,
        size: 15,
      );

  /// Meta / notes — Hanken 400, ~12.75 px.
  static TextStyle get small => _hanken(
        weight: 400,
        size: 12.75,
        height: 1.4,
      );

  /// Uppercase label — Hanken 700, ~11.25 px, +0.2em.
  static TextStyle get eyebrow => _hanken(
        weight: 700,
        size: 11.25,
        letterSpacingEm: 0.2,
      );

  /// Status tag — Hanken 600, ~10.25 px, +0.06em.
  static TextStyle get tag => _hanken(
        weight: 600,
        size: 10.25,
        letterSpacingEm: 0.06,
      );

  /// Primary button label — Hanken 600, 15 px.
  static TextStyle get button => _hanken(
        weight: 600,
        size: 15,
      );

  /// Bottom nav idle — Hanken 500, ~12.5 px, +0.04em.
  static TextStyle get tab => _hanken(
        weight: 500,
        size: 12.5,
        letterSpacingEm: 0.04,
      );

  /// Bottom nav active — Hanken 700.
  static TextStyle get tabActive => _hanken(
        weight: 700,
        size: 12.5,
        letterSpacingEm: 0.04,
      );

  static TextStyle _newsreader({
    required double weight,
    required double size,
    double? height,
    double? letterSpacingEm,
    double? letterSpacingPx,
    bool tabular = false,
  }) {
    final letterSpacing = letterSpacingPx ??
        (letterSpacingEm == null ? null : letterSpacingEm * size);
    return TextStyle(
      fontFamily: serif,
      fontSize: size,
      height: height,
      letterSpacing: letterSpacing,
      fontWeight: _weight(weight),
      fontVariations: <FontVariation>[
        FontVariation('opsz', size.clamp(6.0, 72.0)),
        FontVariation('wght', weight),
      ],
      fontFeatures: tabular
          ? const <FontFeature>[FontFeature.tabularFigures()]
          : null,
    );
  }

  static TextStyle _hanken({
    required double weight,
    required double size,
    double? height,
    double? letterSpacingEm,
  }) {
    final letterSpacing =
        letterSpacingEm == null ? null : letterSpacingEm * size;
    return TextStyle(
      fontFamily: sans,
      fontSize: size,
      height: height,
      letterSpacing: letterSpacing,
      fontWeight: _weight(weight),
      fontVariations: <FontVariation>[
        FontVariation('wght', weight),
      ],
    );
  }

  static FontWeight _weight(double weight) {
    final stepped = (weight / 100).round() * 100;
    return FontWeight.values.firstWhere(
      (w) => w.value == stepped,
      orElse: () => FontWeight.w400,
    );
  }
}
