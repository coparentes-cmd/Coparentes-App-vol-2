import 'package:flutter/material.dart';

/// Coparentes brand colour / spacing / radius tokens
/// (guidelines v2.0 "Teal opiekuńczy" §3, §6, §7).
///
/// Old palette-F names are kept as aliases so call sites do not break in T1.
abstract final class BrandTokens {
  // --- Core Teal palette (book §3.1 / §3.5) ---

  /// `--bg` (muślin — Kinga 29 Nov 2026 / Stage 8 TD10)
  static const Color bg = Color(0xFFF5EEE4);

  /// `--card`
  static const Color card = Color(0xFFD7F7F3);

  /// `--ink`
  static const Color ink = Color(0xFF1D1B17);

  /// `--muted`
  static const Color muted = Color(0xFF393630);

  /// `--line` (1 px separators). Use this Color; [line] is the BorderSide.
  static const Color lineColor = Color(0xFF7AE6D8);

  /// `--brand`
  static const Color brand = Color(0xFF115A51);

  /// `--on-brand` (= `--bg`)
  static const Color onBrand = Color(0xFFF5EEE4);

  /// `--on-brand-2`
  static const Color onBrand2 = Color(0xFFD7F7F3);

  /// `--row-hair`
  static const Color rowHair = Color(0xFFD7F7F3);

  /// `--accent` (logo arcs + Czat stone only; never text on light)
  static const Color accent = Color(0xFFF97154);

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

  /// `--parent-b`
  static const Color parentB = Color(0xFFD7F7F3);

  /// `--parent-b-day`
  static const Color parentBSoft = Color(0xFFD7F7F3);

  // --- Dark ground (§3.2) ---

  static const Color darkGround = Color(0xFF115A51);
  static const Color darkText = Color(0xFFF5EEE4);
  static const Color darkText2 = Color(0xFFD7F7F3);
  static const Color darkLine = Color(0xFF7AE6D8);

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
  static const Color childBoth = Color(0xFF1D1B17);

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

  /// palette-F alias → [lineColor] (decorative lines only)
  static const Color solace = lineColor;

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

  /// Deprecated (T2): not in book §6 scale. Call sites → [space4].
  @Deprecated('Use BrandTokens.space4 — book §6 has no 2 px step')
  static const double space2 = 2;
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

  /// Square corners everywhere (§1 / §7 `--radius:0`).
  static const double radius = 0;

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
