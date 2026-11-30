import 'package:flutter/material.dart';

import '../../../theme/brand_tokens.dart';

/// Child-panel stone fills / gradients / shadows (guidelines §9).
/// Kept here (not BrandTokens) so Stage 7 stays on ALLOWED LIST.
abstract final class ChildStonePalette {
  static const Color planFill = BrandTokens.action; // #963417
  static const Color planTop = Color(0xFFAE4A27);
  static const Color planShadow = Color(0xFF5B1A08);
  static const Color planText = BrandTokens.creamLight; // #F7EEE0

  static const Color calendarFill = BrandTokens.cream; // #EAD2B0
  static const Color calendarTop = Color(0xFFF6E6CC);
  static const Color calendarShadow = Color(0xFF7A6A4F);
  static const Color calendarText = BrandTokens.onColor; // #14160A

  static const Color chatFill = BrandTokens.solace; // #CF893A
  static const Color chatTop = Color(0xFFDE9D50);
  static const Color chatShadow = Color(0xFF6B4210);
  static const Color chatText = BrandTokens.onColor;

  static const Color listFill = BrandTokens.acqua; // #628981
  static const Color listTop = Color(0xFF77A098);
  static const Color listShadow = Color(0xFF2C4943);
  static const Color listText = BrandTokens.onColor;

  /// Top grass overlay start (guidelines §9).
  static const Color grassOverlay = Color(0x8C181A0C); // rgba(24,26,12,.55)
}
