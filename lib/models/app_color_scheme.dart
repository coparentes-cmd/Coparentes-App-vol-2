import 'package:flutter/material.dart';

import '../theme/brand_tokens.dart';

/// Stored appearance profile (server `colorScheme` name). Enum values and
/// wire names are stable; Stage 1b resolves every option to the brand palette.
enum AppColorScheme {
  teal,
  blue,
  purple,
  rose,
  amber,
  green,
}

extension AppColorSchemeExt on AppColorScheme {
  String get label {
    switch (this) {
      case AppColorScheme.teal:
        return 'Coparentes Green';
      case AppColorScheme.blue:
        return 'Electric Blue';
      case AppColorScheme.purple:
        return 'Lavender';
      case AppColorScheme.rose:
        return 'Coral';
      case AppColorScheme.amber:
        return 'Sun Yellow';
      case AppColorScheme.green:
        return 'Mint';
    }
  }

  /// All schemes resolve to brand action (C7 — picker hidden).
  Color get primary => BrandTokens.action;

  Color get light => BrandTokens.creamLight;

  Color get swatch => BrandTokens.action;
}
