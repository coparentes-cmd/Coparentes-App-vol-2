import 'package:coparentes/data/serializers/api_serializers.dart';
import 'package:coparentes/models/app_color_scheme.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Stage 1b AppColorScheme resolution (C7)', () {
    test('every enum value still parses from API name', () {
      for (final scheme in AppColorScheme.values) {
        expect(colorSchemeFromApi(scheme.name), scheme);
        expect(colorSchemeToApi(scheme), scheme.name);
      }
      expect(colorSchemeFromApi(null), AppColorScheme.teal);
      expect(colorSchemeFromApi(''), AppColorScheme.teal);
      expect(colorSchemeFromApi('nope'), AppColorScheme.teal);
    });

    test('every scheme resolves to brand palette', () {
      for (final scheme in AppColorScheme.values) {
        expect(scheme.primary, BrandTokens.action);
        expect(scheme.light, BrandTokens.creamLight);
        expect(scheme.swatch, BrandTokens.action);
      }
    });
  });

  group('Stage 1b deprecated aliases', () {
    test('map to BrandTokens', () {
      // ignore: deprecated_member_use_from_same_package
      expect(AppTheme.primaryTeal, BrandTokens.action);
      // ignore: deprecated_member_use_from_same_package
      expect(AppTheme.parentAColor, BrandTokens.parentA);
      // ignore: deprecated_member_use_from_same_package
      expect(AppTheme.parentBColor, BrandTokens.parentB);
      // ignore: deprecated_member_use_from_same_package
      expect(AppTheme.childColor, BrandTokens.solace);
      // ignore: deprecated_member_use_from_same_package
      expect(AppTheme.surfaceColor, BrandTokens.bg);
      // ignore: deprecated_member_use_from_same_package
      expect(AppTheme.cardColor, BrandTokens.paper);
      // ignore: deprecated_member_use_from_same_package
      expect(AppTheme.textPrimary, BrandTokens.ink);
      // ignore: deprecated_member_use_from_same_package
      expect(AppTheme.textSecondary, BrandTokens.muted);
      // ignore: deprecated_member_use_from_same_package
      expect(AppTheme.dividerColor, BrandTokens.hair);
      // ignore: deprecated_member_use_from_same_package
      expect(AppTheme.errorColor, BrandTokens.action);
      // ignore: deprecated_member_use_from_same_package
      expect(AppTheme.warningColor, BrandTokens.warn);
      // ignore: deprecated_member_use_from_same_package
      expect(AppTheme.successColor, BrandTokens.plus);
      // ignore: deprecated_member_use_from_same_package
      expect(AppTheme.softShadow, isEmpty);
      // ignore: deprecated_member_use_from_same_package
      expect(AppTheme.radiusMd, BrandTokens.radius);
    });
  });

  group('Stage 1b light ThemeData', () {
    test('scaffold, cards, buttons, inputs follow brand tokens', () {
      final theme = AppTheme.buildLight(BrandTokens.action);

      expect(theme.scaffoldBackgroundColor, BrandTokens.bg);
      expect(theme.colorScheme.primary, BrandTokens.action);
      expect(theme.colorScheme.onPrimary, BrandTokens.actionFg);
      expect(theme.colorScheme.secondary, BrandTokens.olive);

      final cardShape = theme.cardTheme.shape! as RoundedRectangleBorder;
      expect(cardShape.borderRadius, BorderRadius.circular(BrandTokens.radius));
      expect(cardShape.side.color, BrandTokens.hair);
      expect(theme.cardTheme.elevation, 0);

      final elevated = theme.elevatedButtonTheme.style!;
      expect(
        elevated.backgroundColor!.resolve({}),
        BrandTokens.action,
      );
      expect(
        elevated.foregroundColor!.resolve({}),
        BrandTokens.actionFg,
      );

      final input = theme.inputDecorationTheme;
      expect(input.fillColor, BrandTokens.paper);
      final enabled = input.enabledBorder! as OutlineInputBorder;
      // T5: form fields 1 px brand (book §8.5 / GO T5).
      expect(enabled.borderSide.color, BrandTokens.brand);
      expect(enabled.borderSide.width, 1);
      expect(enabled.borderRadius, BorderRadius.circular(BrandTokens.radius));
      final focused = input.focusedBorder! as OutlineInputBorder;
      expect(focused.borderSide.color, BrandTokens.brand);
      expect(focused.borderSide.width, 2);
    });
  });
}
