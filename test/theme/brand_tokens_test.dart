import 'package:coparentes/theme/brand_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BrandTokens hex equals Teal guidelines v2.0 §3', () {
    test('core palette', () {
      expect(_hex(BrandTokens.bg), 'FBF9F7');
      expect(_hex(BrandTokens.card), 'D7F7F3');
      expect(_hex(BrandTokens.ink), '1D1B17');
      expect(_hex(BrandTokens.muted), '393630');
      expect(_hex(BrandTokens.lineColor), '7AE6D8');
      expect(_hex(BrandTokens.brand), '115A51');
      expect(_hex(BrandTokens.onBrand), 'FBF9F7');
      expect(_hex(BrandTokens.onBrand2), 'D7F7F3');
      expect(_hex(BrandTokens.rowHair), 'D7F7F3');
      expect(_hex(BrandTokens.accent), 'F97154');
      expect(_hex(BrandTokens.success), '198779');
      expect(_hex(BrandTokens.warn), '993002');
      expect(_hex(BrandTokens.error), 'A12106');
      expect(_hex(BrandTokens.parentA), '115A51');
      expect(_hex(BrandTokens.parentASoft), '7AE6D8');
      expect(_hex(BrandTokens.parentB), 'D7F7F3');
      expect(_hex(BrandTokens.parentBSoft), 'D7F7F3');
    });

    test('palette-F aliases map to Teal values', () {
      expect(_hex(BrandTokens.paper), 'FBF9F7');
      expect(_hex(BrandTokens.creamLight), 'FBF9F7');
      expect(_hex(BrandTokens.cream), 'D7F7F3');
      expect(_hex(BrandTokens.olive), '1D1B17');
      expect(_hex(BrandTokens.hair), '7AE6D8');
      expect(_hex(BrandTokens.action), '115A51');
      expect(_hex(BrandTokens.actionFg), 'FBF9F7');
      expect(_hex(BrandTokens.acqua), '198779');
      expect(_hex(BrandTokens.solace), '7AE6D8');
      expect(_hex(BrandTokens.solaceSoft), 'FBF9F7');
      expect(_hex(BrandTokens.rejectSoft), 'FBF9F7');
      expect(_hex(BrandTokens.gold), '393630');
      expect(_hex(BrandTokens.plus), '115A51');
      expect(_hex(BrandTokens.onColor), '1D1B17');
    });

    test('header tints §3.3 / TD8 (temporary light A)', () {
      expect(_hex(BrandTokens.headerParentA), 'D7F7F3');
      expect(_hex(BrandTokens.headerParentB), 'D7F7F3');
    });

    test('dark ground §3.2', () {
      expect(_hex(BrandTokens.darkGround), '115A51');
      expect(_hex(BrandTokens.darkText), 'FBF9F7');
      expect(_hex(BrandTokens.darkText2), 'D7F7F3');
      expect(_hex(BrandTokens.darkLine), '7AE6D8');
    });

    test('DATA palette TD6', () {
      expect(_hex(BrandTokens.dataSchool), '115A51');
      expect(_hex(BrandTokens.dataHealth), 'D12B07');
      expect(_hex(BrandTokens.dataActivity), '198779');
      expect(_hex(BrandTokens.dataClothes), '6B2102');
      expect(_hex(BrandTokens.dataFood), '7AE6D8');
      expect(_hex(BrandTokens.dataHoliday), '393630');
      expect(BrandTokens.dataOther, const Color(0x00000000));
      expect(_hex(BrandTokens.childFirst), 'D12B07');
      expect(_hex(BrandTokens.childSecond), '198779');
      expect(_hex(BrandTokens.childThird), '6B2102');
      expect(_hex(BrandTokens.childFourth), '393630');
      expect(_hex(BrandTokens.childBoth), '1D1B17');
    });

    test('spacing / radius / tap / lines', () {
      // ignore: deprecated_member_use_from_same_package
      expect(BrandTokens.space2, 2);
      expect(BrandTokens.space4, 4);
      expect(BrandTokens.space8, 8);
      expect(BrandTokens.space12, 12);
      expect(BrandTokens.space16, 16);
      expect(BrandTokens.space24, 24);
      expect(BrandTokens.space32, 32);
      expect(BrandTokens.space48, 48);
      expect(BrandTokens.gutter, 20);
      expect(BrandTokens.radius, 0);
      expect(BrandTokens.radiusTile, 10);
      expect(BrandTokens.radiusPill, 16);
      expect(BrandTokens.tabHeight, 56);
      expect(BrandTokens.lineWidth, 1);
      expect(BrandTokens.hairlineWidth, 1);
      expect(BrandTokens.tap, 44);
      expect(BrandTokens.line.color, BrandTokens.lineColor);
      expect(BrandTokens.hairline.color, BrandTokens.hair);
    });
  });
}

String _hex(Color c) {
  final value = c.toARGB32() & 0xFFFFFF;
  return value.toRadixString(16).toUpperCase().padLeft(6, '0');
}
