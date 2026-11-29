import 'package:flutter/material.dart';

/// Coparentes brand colour / spacing / radius tokens (guidelines §3.5, §3.3, §6).
///
/// Nothing in the app uses these yet (Stage 1a). Later stages migrate UI here.
abstract final class BrandTokens {
  // --- Colours (§3.5) ---
  static const Color bg = Color(0xFFF5EEE4);
  static const Color paper = Color(0xFFFFFCF6);
  static const Color creamLight = Color(0xFFF7EEE0);
  static const Color cream = Color(0xFFEAD2B0);
  static const Color olive = Color(0xFF3B3F21);
  static const Color ink = Color(0xFF2A2D16);
  static const Color muted = Color(0xFF4F5240);
  static const Color hair = Color(0xFFDDDFCB);
  static const Color action = Color(0xFF963417);
  static const Color actionFg = Color(0xFFF7EEE0);
  static const Color acqua = Color(0xFF628981);
  static const Color parentA = Color(0xFF3F6A62);
  static const Color parentASoft = Color(0xFFBFD5D0);
  static const Color parentB = Color(0xFFA8C6C0);
  static const Color parentBSoft = Color(0xFFE7EFEC);
  static const Color solace = Color(0xFFCF893A);
  static const Color solaceSoft = Color(0xFFF3DDB8);
  static const Color warn = Color(0xFF7A4A12);
  static const Color rejectSoft = Color(0xFFEFD5C8);
  static const Color gold = Color(0xFF7A5A2E);
  static const Color plus = Color(0xFF2F5A52);
  static const Color onColor = Color(0xFF14160A);

  /// Dashboard header tint when child is with Parent A (§3.3).
  static const Color headerParentA = Color(0xFFBDD2CD);

  /// Dashboard header tint when child is with Parent B (§3.3).
  static const Color headerParentB = Color(0xFFE6C3B2);

  // --- Spacing (allowed steps §6) ---
  static const double space2 = 2;
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space48 = 48;

  /// Side gutter minimum (§6 / §3.5 `--gutter`).
  static const double gutter = 16;

  // --- Shape / lines / tap ---
  /// Square corners everywhere (§1 / §3.5 `--radius:0`).
  static const double radius = 0;

  /// Olive rule width (`--line`).
  static const double lineWidth = 1;

  /// Hair separator width (`--hairline`).
  static const double hairlineWidth = 1;

  /// Minimum touch target (§1 / §3.5 `--tap`).
  static const double tap = 44;

  static const BorderSide line = BorderSide(color: olive, width: lineWidth);
  static const BorderSide hairline = BorderSide(color: hair, width: hairlineWidth);
}
