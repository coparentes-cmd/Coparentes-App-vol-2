import 'package:flutter/material.dart';

/// Coparentes brand colour / spacing / radius tokens
/// (guidelines v2.0 "Teal opiekuńczy" §3, §6, §7).
///
/// Old palette-F names are kept as aliases so call sites do not break in T1.
abstract final class BrandTokens {
  // --- Core Teal palette (book §3.1 / §3.5) ---

  /// `--bg` (v7 mock — warm paper `#F9F5EF`)
  static const Color bg = Color(0xFFF9F5EF);

  /// `--card` (Variant A — zwykłe karty = muślin)
  static const Color card = Color(0xFFF5EEE4);

  /// `--ink` (trial — `#181826`)
  static const Color ink = Color(0xFF181826);

  /// `--muted`
  static const Color muted = Color(0xFF393630);

  /// `--line` (1 px separators). Variant A live: dark brand teal (was `#7AE6D8`).
  static const Color lineColor = Color(0xFF115A51);

  /// `--brand`
  static const Color brand = Color(0xFF115A51);

  /// Primary button drop shadow (v7 — `#0B3F39`).
  static const Color buttonShadow = Color(0xFF0B3F39);

  /// Event / health dot in calendar (v7 — `#D12B07`).
  static const Color eventDot = Color(0xFFD12B07);

  /// `--on-brand` (= `--bg`)
  static const Color onBrand = Color(0xFFF9F5EF);

  /// `--on-brand-2`
  static const Color onBrand2 = Color(0xFF91E4E1);

  /// `--row-hair` (Q2 open — keep until Kinga decides)
  static const Color rowHair = Color(0xFFD7F7F3);

  /// `--accent` (coral — counters / important dots / Czat stone; never text on light)
  static const Color accent = Color(0xFFF97154);

  /// `--highlight` (Variant A — wyróżnione karty, np. „Dziś”, info banners)
  static const Color highlight = Color(0xFFFED2BF);

  /// `--success` (large text / graphics only)
  static const Color success = Color(0xFF198779);

  /// `--warn`
  static const Color warn = Color(0xFF993002);

  /// `--error`
  static const Color error = Color(0xFFA12106);

  /// `--parent-a`
  static const Color parentA = Color(0xFF115A51);

  /// `--parent-a-day`
  static const Color parentASoft = Color(0xFF7AE6D8);

  /// `--parent-b` (Variant A — jasny turkus)
  static const Color parentB = Color(0xFF91E4E1);

  /// `--parent-b-day` (Q2 open — keep until Kinga decides)
  static const Color parentBSoft = Color(0xFFD7F7F3);

  /// Wypełnienie dnia rodzica A w kalendarzu (siatka, legenda, tydzień).
  /// v7: brzoskwinia (stałe Mama/parentA — bez mapowania „Ty”).
  static const Color calendarFillA = Color(0xFFFED2BF);

  /// Wypełnienie dnia rodzica B w kalendarzu — jasny turkus (v7).
  static const Color calendarFillB = Color(0xFF91E4E1);

  // --- Dark ground (§3.2) ---

  static const Color darkGround = Color(0xFF115A51);
  static const Color darkText = Color(0xFFF9F5EF);
  static const Color darkText2 = Color(0xFF91E4E1);
  static const Color darkLine = Color(0xFF115A51);

  // --- DATA palette (TD3 / TD6, approved Kinga 30 Nov 2026) ---

  static const Color dataSchool = Color(0xFF115A51);
  static const Color dataHealth = Color(0xFFD12B07);
  static const Color dataActivity = Color(0xFF198779);
  static const Color dataClothes = Color(0xFF6B2102);
  static const Color dataFood = Color(0xFF7AE6D8);
  static const Color dataHoliday = Color(0xFF393630);
  static const Color dataOther = Color(0x00000000); // hollow dot + muted ring in UI
  static const Color childFirst = Color(0xFFD12B07);
  static const Color childSecond = Color(0xFF198779);
  static const Color childThird = Color(0xFF6B2102);
  static const Color childFourth = Color(0xFF393630);
  static const Color childBoth = Color(0xFF082D28);

  // --- Palette-F aliases (names kept; values = Teal) ---

  /// palette-F alias → [bg]
  static const Color paper = bg;

  /// palette-F alias → [onBrand] / [bg]
  static const Color creamLight = onBrand;

  /// palette-F alias → [card]
  static const Color cream = card;

  /// palette-F alias → [ink]
  static const Color olive = ink;

  /// palette-F alias → [lineColor]
  static const Color hair = lineColor;

  /// palette-F alias → [brand]
  static const Color action = brand;

  /// palette-F alias → [onBrand]
  static const Color actionFg = onBrand;

  /// palette-F alias → [success]
  static const Color acqua = success;

  /// palette-F alias → soft teal fill (kept light; lines use [lineColor]/
  static const Color solace = parentASoft;

  /// palette-F alias → [bg] (pending tag bg; warn border applied in T5)
  static const Color solaceSoft = bg;

  /// palette-F alias → [bg] (rejected tag bg; error border applied in T5)
  static const Color rejectSoft = bg;

  /// palette-F alias → [muted]
  static const Color gold = muted;

  /// palette-F alias → [brand]
  static const Color plus = brand;

  /// palette-F alias → [ink]
  static const Color onColor = ink;

  /// Dashboard header when child is with Parent A (= [darkGround] / [brand]).
  static const Color headerParentA = darkGround;

  /// Dashboard header when child is with Parent B (= [card]).
  static const Color headerParentB = card;

  // --- Spacing (allowed steps §6: 4/8/12/16/24/32/48) ---

  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space48 = 48;

  /// Side gutter (§3.5 / §6 `--gutter`: 20).
  static const double gutter = 20;

  // --- Shape / lines / tap ---

  /// Square corners for cards / rows / calendar days (§1 / §7 `--radius:0`).
  static const double radius = 0;

  /// Action buttons only — soft Apple-like continuous corner (not cards/rows).
  static const double radiusButton = 14;

  static BorderRadius get buttonBorderRadius =>
      BorderRadius.circular(radiusButton);

  /// Nested button radius = card radius − border − padding.
  /// With a lot of padding, never below half the card radius.
  /// Square card (`outerRadius` 0) → 0.
  static double nestedRadius({
    required double outerRadius,
    double border = 0,
    required double padding,
  }) {
    if (outerRadius <= 0) return 0;
    final inner = outerRadius - border - padding;
    final floor = outerRadius / 2;
    return inner < floor ? floor : inner;
  }

  static BorderRadius nestedButtonBorderRadius({
    required double outerRadius,
    double border = 0,
    required double padding,
  }) =>
      BorderRadius.circular(
        nestedRadius(
          outerRadius: outerRadius,
          border: border,
          padding: padding,
        ),
      );

  /// Logo tile radius (§7 `--radius-tile`).
  static const double radiusTile = 10;

  /// Active-tab pill radius (§7 `--radius-pill`).
  static const double radiusPill = 16;

  /// Bottom-bar item height (§3.5 `--tab-h`).
  static const double tabHeight = 56;

  /// Line width (`--line`).
  static const double lineWidth = 1;

  /// Hair separator width (`--hairline`).
  static const double hairlineWidth = 1;

  /// Minimum touch target (§1 / §3.5 `--tap`).
  static const double tap = 44;

  /// 1 px `--line` border side.
  static const BorderSide line = BorderSide(color: lineColor, width: lineWidth);

  /// Hair separator (same colour as `--line` after Teal remap).
  static const BorderSide hairline =
      BorderSide(color: hair, width: hairlineWidth);
}
