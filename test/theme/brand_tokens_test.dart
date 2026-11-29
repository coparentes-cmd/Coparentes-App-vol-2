import 'dart:math' as math;

import 'package:coparentes/theme/brand_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BrandTokens hex equals guidelines §3.5 / §3.3', () {
    test('core palette', () {
      expect(_hex(BrandTokens.bg), 'F5EEE4');
      expect(_hex(BrandTokens.paper), 'FFFCF6');
      expect(_hex(BrandTokens.creamLight), 'F7EEE0');
      expect(_hex(BrandTokens.cream), 'EAD2B0');
      expect(_hex(BrandTokens.olive), '3B3F21');
      expect(_hex(BrandTokens.ink), '2A2D16');
      expect(_hex(BrandTokens.muted), '4F5240');
      expect(_hex(BrandTokens.hair), 'DDDFCB');
      expect(_hex(BrandTokens.action), '963417');
      expect(_hex(BrandTokens.actionFg), 'F7EEE0');
      expect(_hex(BrandTokens.acqua), '628981');
      expect(_hex(BrandTokens.parentA), '3F6A62');
      expect(_hex(BrandTokens.parentASoft), 'BFD5D0');
      expect(_hex(BrandTokens.parentB), 'A8C6C0');
      expect(_hex(BrandTokens.parentBSoft), 'E7EFEC');
      expect(_hex(BrandTokens.solace), 'CF893A');
      expect(_hex(BrandTokens.solaceSoft), 'F3DDB8');
      expect(_hex(BrandTokens.warn), '7A4A12');
      expect(_hex(BrandTokens.rejectSoft), 'EFD5C8');
      expect(_hex(BrandTokens.gold), '7A5A2E');
      expect(_hex(BrandTokens.plus), '2F5A52');
      expect(_hex(BrandTokens.onColor), '14160A');
    });

    test('header tints §3.3', () {
      expect(_hex(BrandTokens.headerParentA), 'BDD2CD');
      expect(_hex(BrandTokens.headerParentB), 'E6C3B2');
    });

    test('spacing / radius / tap / lines', () {
      expect(BrandTokens.space2, 2);
      expect(BrandTokens.space4, 4);
      expect(BrandTokens.space8, 8);
      expect(BrandTokens.space12, 12);
      expect(BrandTokens.space16, 16);
      expect(BrandTokens.space24, 24);
      expect(BrandTokens.space32, 32);
      expect(BrandTokens.space48, 48);
      expect(BrandTokens.gutter, 16);
      expect(BrandTokens.radius, 0);
      expect(BrandTokens.lineWidth, 1);
      expect(BrandTokens.hairlineWidth, 1);
      expect(BrandTokens.tap, 44);
    });
  });

  group('BrandTokens contrast ≥ guidelines §4', () {
    const pairs = <_ContrastPair>[
      _ContrastPair('2A2D16', 'F5EEE4', 12.3),
      _ContrastPair('3B3F21', 'F5EEE4', 9.5),
      _ContrastPair('4F5240', 'F5EEE4', 7.0),
      _ContrastPair('963417', 'F5EEE4', 6.5),
      _ContrastPair('2F5A52', 'F5EEE4', 6.7),
      _ContrastPair('7A5A2E', 'F5EEE4', 5.5),
      _ContrastPair('3F6A62', 'F5EEE4', 5.3),
      _ContrastPair('628981', 'F5EEE4', 3.4),
      _ContrastPair('CF893A', 'F5EEE4', 2.5),
      _ContrastPair('F7EEE0', '963417', 6.5),
      _ContrastPair('F7EEE0', '3F6A62', 5.3),
      _ContrastPair('3B3F21', 'A8C6C0', 6.0),
      _ContrastPair('3B3F21', 'EAD2B0', 7.5),
      _ContrastPair('7A4A12', 'F3DDB8', 5.6),
      _ContrastPair('963417', 'EFD5C8', 5.4),
      _ContrastPair('F7EEE0', '3B3F21', 9.5),
      _ContrastPair('CF893A', '3B3F21', 3.8),
      _ContrastPair('B9B89E', '2A2D16', 7.0),
      _ContrastPair('14160A', '628981', 4.7),
      _ContrastPair('14160A', 'CF893A', 6.4),
    ];

    for (final pair in pairs) {
      test('${pair.fg} on ${pair.bg} ≥ ${pair.minRatio}', () {
        final ratio = _contrastRatio(_color(pair.fg), _color(pair.bg));
        // §4 lists one-decimal rounded ratios (e.g. 6.35 → 6.4). Allow 0.1 slack.
        expect(
          ratio,
          greaterThanOrEqualTo(pair.minRatio - 0.1),
          reason: 'got ${ratio.toStringAsFixed(2)} for ${pair.fg}/${pair.bg}',
        );
      });
    }
  });
}

class _ContrastPair {
  const _ContrastPair(this.fg, this.bg, this.minRatio);
  final String fg;
  final String bg;
  final double minRatio;
}

String _hex(Color c) {
  final value = c.toARGB32() & 0xFFFFFF;
  return value.toRadixString(16).toUpperCase().padLeft(6, '0');
}

Color _color(String hex) => Color(int.parse('FF$hex', radix: 16));

double _relativeLuminance(Color c) {
  double channel(int v) {
    final s = v / 255.0;
    return s <= 0.03928 ? s / 12.92 : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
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
