import 'dart:math' as math;

import 'package:coparentes/theme/brand_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Asserts every contrast pair from brand book v2.0 §4 against real tokens.
void main() {
  group('BrandTokens contrast ≥ guidelines v2.0 §4', () {
    final pairs = <_ContrastPair>[
      // Ratios recomputed for Variant A (Stage W).
      _ContrastPair('ink on bg', BrandTokens.ink, BrandTokens.bg, 13.7),
      _ContrastPair('muted on bg', BrandTokens.muted, BrandTokens.bg, 11.1),
      _ContrastPair('brand on bg', BrandTokens.brand, BrandTokens.bg, 7.4),
      _ContrastPair('warn on bg', BrandTokens.warn, BrandTokens.bg, 7.0),
      _ContrastPair('error on bg', BrandTokens.error, BrandTokens.bg, 7.1),
      _ContrastPair(
        'success on bg (large/graphics)',
        BrandTokens.success,
        BrandTokens.bg,
        4.0,
      ),
      _ContrastPair(
        'accent on bg (fill only — documented ~2.6)',
        BrandTokens.accent,
        BrandTokens.bg,
        2.6,
      ),
      _ContrastPair(
        'lineColor on bg (dark separators)',
        BrandTokens.lineColor,
        BrandTokens.bg,
        7.4,
      ),
      _ContrastPair('ink on card', BrandTokens.ink, BrandTokens.card, 12.9),
      _ContrastPair('muted on card', BrandTokens.muted, BrandTokens.card, 10.5),
      _ContrastPair('brand on card', BrandTokens.brand, BrandTokens.card, 7.0),
      _ContrastPair('warn on card', BrandTokens.warn, BrandTokens.card, 6.6),
      _ContrastPair(
        'ink on highlight',
        BrandTokens.ink,
        BrandTokens.highlight,
        10.7,
      ),
      _ContrastPair(
        'ink on parentB',
        BrandTokens.ink,
        BrandTokens.parentB,
        10.2,
      ),
      _ContrastPair(
        'onBrand on brand',
        BrandTokens.onBrand,
        BrandTokens.brand,
        7.4,
      ),
      _ContrastPair(
        'onBrand2 on brand',
        BrandTokens.onBrand2,
        BrandTokens.brand,
        5.5,
      ),
      _ContrastPair(
        'ink on parentASoft (Parent A day)',
        BrandTokens.ink,
        BrandTokens.parentASoft,
        10.0,
      ),
      _ContrastPair(
        'ink on accent (Czat stone / coral fill)',
        BrandTokens.ink,
        BrandTokens.accent,
        5.3,
      ),
    ];

    for (final pair in pairs) {
      test('${pair.label} ≥ ${pair.minRatio}', () {
        final ratio = _contrastRatio(pair.fg, pair.bg);
        // §4 lists one-decimal rounded ratios. Allow 0.1 slack.
        expect(
          ratio,
          greaterThanOrEqualTo(pair.minRatio - 0.1),
          reason:
              'got ${ratio.toStringAsFixed(2)} for ${pair.label} '
              '(${_hex(pair.fg)} on ${_hex(pair.bg)})',
        );
      });
    }
  });
}

class _ContrastPair {
  const _ContrastPair(this.label, this.fg, this.bg, this.minRatio);
  final String label;
  final Color fg;
  final Color bg;
  final double minRatio;
}

String _hex(Color c) {
  final value = c.toARGB32() & 0xFFFFFF;
  return value.toRadixString(16).toUpperCase().padLeft(6, '0');
}

double _relativeLuminance(Color c) {
  double channel(int v) {
    final s = v / 255.0;
    return s <= 0.03928
        ? s / 12.92
        : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }

  final argb = c.toARGB32();
  final r = channel((argb >> 16) & 0xFF);
  final g = channel((argb >> 8) & 0xFF);
  final b = channel(argb & 0xFF);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contrastRatio(Color a, Color b) {
  final l1 = _relativeLuminance(a);
  final l2 = _relativeLuminance(b);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}
