import 'package:coparentes/features/child/widgets/child_stone_palette.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

String _hex(Color c) {
  final value = c.toARGB32() & 0xFFFFFF;
  return value.toRadixString(16).toUpperCase().padLeft(6, '0');
}

void main() {
  test('ChildStonePalette matches Teal book §9', () {
    expect(_hex(ChildStonePalette.planFill), 'FED2BF');
    expect(_hex(ChildStonePalette.planTop), 'FEDBCC');
    expect(_hex(ChildStonePalette.planShadow), 'C8784B');
    expect(_hex(ChildStonePalette.planText), _hex(BrandTokens.ink));

    expect(_hex(ChildStonePalette.calendarFill), 'D7F7F3');
    expect(_hex(ChildStonePalette.calendarFill), _hex(BrandTokens.parentBSoft));
    expect(_hex(ChildStonePalette.calendarTop), 'E2F9F6');
    expect(_hex(ChildStonePalette.calendarShadow), '26C1AD');
    expect(_hex(ChildStonePalette.calendarText), _hex(BrandTokens.ink));

    expect(_hex(ChildStonePalette.chatFill), 'F97154');
    expect(_hex(ChildStonePalette.chatTop), 'FA846B');
    expect(_hex(ChildStonePalette.chatShadow), 'A12106');
    expect(_hex(ChildStonePalette.chatText), _hex(BrandTokens.ink));

    expect(_hex(ChildStonePalette.listFill), '115A51');
    expect(_hex(ChildStonePalette.listTop), '177A6E');
    expect(_hex(ChildStonePalette.listShadow), '082D28');
    expect(_hex(ChildStonePalette.listText), _hex(BrandTokens.onBrand));

    expect(ChildStonePalette.planFill, BrandTokens.highlight);
    expect(ChildStonePalette.plushGround, BrandTokens.brand);
    expect(ChildStonePalette.chatFill, BrandTokens.accent);
    expect(ChildStonePalette.listFill, BrandTokens.brand);
    expect(ChildStonePalette.hubGround, BrandTokens.parentASoft);
  });
}
