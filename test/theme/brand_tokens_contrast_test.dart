import 'dart:math' as math;

import 'package:coparentes/theme/brand_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Asserts every contrast pair from brand book v2.0 §4 against real tokens.
void main() {
  group('BrandTokens contrast ≥ guidelines v2.0 §4', () {
    final pairs = <_ContrastPair>[
      // Ratios recomputed for muslin `--bg` `#F5EEE4` (TD10 / Stage 8).
      _ContrastPair('ink on bg', BrandTokens.ink, BrandTokens.bg, 14.9),
      _ContrastPair('muted on bg', BrandTokens.muted, BrandTokens.bg, 10.5),
      _ContrastPair('brand on bg', BrandTokens.brand, BrandTokens.bg, 7.0),
      _ContrastPair('warn on bg', BrandTokens.warn, BrandTokens.bg, 6.6),
      _ContrastPair('error on bg', BrandTokens.error, BrandTokens.bg, 6.7),
      _ContrastPair(
        'success on bg (large/graphics)',
        BrandTokens.success,
        BrandTokens.bg,
        3.8,
      ),
      _ContrastPair(
        'accent on bg (logo only — documented 2.4)',
        BrandTokens.accent,
        BrandTokens.bg,
        2.4,
      ),
      _ContrastPair(
        'lineColor on bg (lines only — documented 1.3)',
        BrandTokens.lineColor,
        BrandTokens.bg,
        1.3,
      ),
      _ContrastPair('ink on card', BrandTokens.ink, BrandTokens.card, 15.1),
      _ContrastPair('muted on card', BrandTokens.muted, BrandTokens.card, 10.6),
      _ContrastPair('brand on card', BrandTokens.brand, BrandTokens.card, 7.1),
      _ContrastPair('warn on card', BrandTokens.warn, BrandTokens.card, 6.7),
      _ContrastPair(
        'onBrand on brand',
        BrandTokens.onBrand,
        BrandTokens.brand,
        7.0,
      ),
      _ContrastPair(
        'onBrand2 on brand',
        BrandTokens.onBrand2,
        BrandTokens.brand,
        7.1,
      ),
      _ContrastPair(
        'lineColor on brand',
        BrandTokens.lineColor,
        BrandTokens.brand,
        5.4,
      ),
      _ContrastPair(
        'ink on lineColor (Parent A day)',
        BrandTokens.ink,
        BrandTokens.lineColor,
        11.6,
      ),
      _ContrastPair(
        'ink on accent (Czat stone)',
        BrandTokens.ink,
        BrandTokens.accent,
        6.2,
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
