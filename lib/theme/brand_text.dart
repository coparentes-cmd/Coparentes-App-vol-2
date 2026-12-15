import 'package:flutter/material.dart';

/// Brand type scale — Teal v2.0 §5 (parent app: exactly five sizes).
///
/// Newsreader 500 only for [hero]. Everything else is Hanken Grotesk.
/// Old palette-F getter names are kept as aliases (T2).
///
/// Child panel: use [BrandTextChild] — frozen pre-T2 metrics (§9 / GO T2).
abstract final class BrandText {
  static const String serif = 'Newsreader';
  static const String sans = 'HankenGrotesk';

  static const String polishDiacriticsSample = 'ąćęłńóśźż ĄĆĘŁŃÓŚŹŻ';

  // --- Five-size scale (book §5) ---

  /// `hero` — 34 / 1.1 Newsreader 500. One line per screen.
  static TextStyle get hero => _newsreader(
        weight: 500,
        size: 34,
        height: 1.1,
        tabular: true,
      );

  /// `l` — 22 / 1.2 Hanken 600, tracking −0.01em.
  static TextStyle get l => _hanken(
        weight: 600,
        size: 22,
        height: 1.2,
        letterSpacingEm: -0.01,
      );

  /// `m` — 17 / 1.4 Hanken 500.
  static TextStyle get m => _hanken(
        weight: 500,
        size: 17,
        height: 1.4,
      );

  /// `s` — 15 / 1.4 Hanken 400.
  static TextStyle get s => _hanken(
        weight: 400,
        size: 15,
        height: 1.4,
      );

  /// `xs` — 13 / 1.3 Hanken 600, tracking 0.08em (eyebrows / labels).
  static TextStyle get xs => _hanken(
        weight: 600,
        size: 13,
        height: 1.3,
        letterSpacingEm: 0.08,
      );

  // --- Palette-F aliases → five-size tokens ---

  /// palette-F alias → [hero]
  static TextStyle get displayXl => hero;

  /// palette-F alias → [hero]
  static TextStyle get display => hero;

  /// palette-F alias → [l]
  static TextStyle get h1 => l;

  /// palette-F alias → [l]
  static TextStyle get h2 => l;

  /// palette-F alias → [hero]
  static TextStyle get amountL => hero;

  /// palette-F alias → [l]
  static TextStyle get dateL => l;

  /// palette-F alias → [l]
  static TextStyle get navItem => l;

  /// palette-F alias → [m]
  static TextStyle get item => m;

  /// palette-F alias → [s]
  static TextStyle get body => s;

  /// palette-F alias → [s] @ 600
  static TextStyle get bodyStrong => _hanken(
        weight: 600,
        size: 15,
        height: 1.4,
      );

  /// palette-F alias → [s] (meta)
  static TextStyle get small => s;

  /// palette-F alias → [xs]
  static TextStyle get eyebrow => xs;

  /// palette-F alias → [xs] with tighter tracking (tags)
  static TextStyle get tag => _hanken(
        weight: 600,
        size: 13,
        height: 1.3,
        letterSpacingEm: 0.06,
      );

  /// palette-F alias → [s] @ 600 (buttons)
  static TextStyle get button => _hanken(
        weight: 600,
        size: 15,
        height: 1.4,
      );

  /// palette-F alias → [xs] @ 500 (idle tab)
  static TextStyle get tab => _hanken(
        weight: 500,
        size: 13,
        height: 1.3,
        letterSpacingEm: 0.04,
      );

  /// palette-F alias → [xs] @ 700 (active tab)
  static TextStyle get tabActive => _hanken(
        weight: 700,
        size: 13,
        height: 1.3,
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

/// Pre-T2 (palette F) type metrics frozen for the **child panel**
/// (stones + destination screens). Parent app uses [BrandText] (Teal §5).
///
/// GO T2: five-size scale applies to the parent app only (book §9).
abstract final class BrandTextChild {
  static const String serif = BrandText.serif;
  static const String sans = BrandText.sans;

  static TextStyle get body => _hanken(weight: 400, size: 15, height: 1.45);

  static TextStyle get bodyStrong => _hanken(weight: 600, size: 15);

  static TextStyle get small =>
      _hanken(weight: 400, size: 12.75, height: 1.4);

  static TextStyle get eyebrow =>
      _hanken(weight: 700, size: 11.25, letterSpacingEm: 0.2);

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
      fontWeight: BrandText._weight(weight),
      fontVariations: <FontVariation>[
        FontVariation('wght', weight),
      ],
    );
  }
}
