import 'package:flutter/material.dart';

import '../../../theme/brand_tokens.dart';

/// Child-panel stone fills / gradients / shadows (Teal book §9 / T6).
abstract final class ChildStonePalette {
  // Plan na dziś — peach (Kinga, 3 Dec 2026, plush stones)
  static const Color planFill = BrandTokens.highlight; // #FED2BF
  static const Color planTop = Color(0xFFFEDBCC);
  static const Color planShadow = Color(0xFFC8784B);
  static const Color planText = BrandTokens.ink; // #082D28

  // Kalendarz — book §9 `#D7F7F3` (not Variant A `card` muslin).
  static const Color calendarFill = BrandTokens.parentBSoft; // #D7F7F3
  static const Color calendarTop = Color(0xFFE2F9F6);
  static const Color calendarShadow = Color(0xFF26C1AD);
  static const Color calendarText = BrandTokens.ink; // #1D1B17

  // Czat (coral accent — only logo + this stone)
  static const Color chatFill = BrandTokens.accent; // #F97154
  static const Color chatTop = Color(0xFFFA846B);
  static const Color chatShadow = Color(0xFFA12106);
  static const Color chatText = BrandTokens.ink;

  // Lista
  static const Color listFill = BrandTokens.parentASoft; // #7AE6D8
  static const Color listTop = Color(0xFF8BE9DD);
  static const Color listShadow = Color(0xFF1C9485);
  static const Color listText = BrandTokens.ink;

  /// Plush hub background (Kinga, 3 Dec 2026 — replaces the grass photo).
  static const Color plushGround = BrandTokens.brand; // #115A51

  /// Top grass overlay start (guidelines §9 — unchanged).
  static const Color grassOverlay = Color(0x8C181A0C); // rgba(24,26,12,.55)
}
