import 'package:flutter/material.dart';

import 'brand_tokens.dart';

class AppTheme {
  // --- Deprecated aliases → BrandTokens (Stage 1b). Call sites migrate later. ---

  @Deprecated('Use BrandTokens.action')
  static const Color primaryTeal = BrandTokens.action;

  @Deprecated('Use BrandTokens.olive')
  static const Color primaryDark = BrandTokens.olive;

  @Deprecated('Use BrandTokens.cream')
  static const Color primaryLight = BrandTokens.cream;

  @Deprecated('Use BrandTokens.acqua')
  static const Color accentColor = BrandTokens.acqua;

  @Deprecated('Use BrandTokens.headerParentA')
  static const Color brandHeaderBlue = BrandTokens.headerParentA;

  @Deprecated('Use BrandTokens.rejectSoft')
  static const Color coralColor = BrandTokens.rejectSoft;

  @Deprecated('Use BrandTokens.solace')
  static const Color yellowColor = BrandTokens.solace;

  @Deprecated('Use BrandTokens.gold')
  static const Color purpleColor = BrandTokens.gold;

  @Deprecated('Use BrandTokens.bg')
  static const Color surfaceColor = BrandTokens.bg;

  @Deprecated('Use BrandTokens.paper')
  static const Color cardColor = BrandTokens.paper;

  @Deprecated('Use BrandTokens.action')
  static const Color errorColor = BrandTokens.action;

  @Deprecated('Use BrandTokens.warn')
  static const Color warningColor = BrandTokens.warn;

  @Deprecated('Use BrandTokens.plus')
  static const Color successColor = BrandTokens.plus;

  @Deprecated('Use BrandTokens.ink')
  static const Color textPrimary = BrandTokens.ink;

  @Deprecated('Use BrandTokens.muted')
  static const Color textSecondary = BrandTokens.muted;

  @Deprecated('Use BrandTokens.muted')
  static const Color textHint = BrandTokens.muted;

  @Deprecated('Use BrandTokens.hair')
  static const Color dividerColor = BrandTokens.hair;

  @Deprecated('Use BrandTokens.acqua')
  static const Color immutableBadge = BrandTokens.acqua;

  @Deprecated('Use BrandTokens.action')
  static const Color highConflictColor = BrandTokens.action;

  @Deprecated('Use BrandTokens.parentA')
  static const Color parentAColor = BrandTokens.parentA;

  @Deprecated('Use BrandTokens.parentB')
  static const Color parentBColor = BrandTokens.parentB;

  @Deprecated('Use BrandTokens.solace')
  static const Color childColor = BrandTokens.solace;

  @Deprecated('Use BrandTokens.muted')
  static const Color observerColor = BrandTokens.muted;

  /// Aliases aligned with [BrandTokens.radius] (kept for existing call sites).
  @Deprecated('Use BrandTokens.radius')
  static const double radiusMd = BrandTokens.radius;

  @Deprecated('Use BrandTokens.radius')
  static const double radiusLg = BrandTokens.radius;

  @Deprecated('Use BrandTokens.radius')
  static const double radiusXl = BrandTokens.radius;

  /// Solid brand fill stand-in (gradients removed from shared widgets).
  @Deprecated('Use BrandTokens.action — gradients removed from shared UI')
  static const LinearGradient brandGradient = LinearGradient(
    colors: [BrandTokens.action, BrandTokens.action],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  /// Brand has no elevation shadows in the parent app.
  @Deprecated('Brand uses no shadows — prefer an empty list')
  static List<BoxShadow> get softShadow => const <BoxShadow>[];

  /// Cream / light text on filled brand actions.
  static Color onBrandFill(Color fill) {
    if (fill == BrandTokens.action ||
        fill == BrandTokens.parentA ||
        fill == BrandTokens.plus ||
        // ignore: deprecated_member_use_from_same_package
        fill == primaryTeal ||
        // ignore: deprecated_member_use_from_same_package
        fill == coralColor ||
        // ignore: deprecated_member_use_from_same_package
        fill == highConflictColor) {
      return BrandTokens.actionFg;
    }
    if (fill == BrandTokens.parentB || fill == BrandTokens.solace) {
      return BrandTokens.olive;
    }
    return BrandTokens.actionFg;
  }

  static ThemeData buildLight(Color primary) {
    // C7: callers still pass AppColorScheme.primary; all schemes resolve to brand.
    final resolvedPrimary =
        primary == BrandTokens.action ? primary : BrandTokens.action;
    final scheme = ColorScheme(
      brightness: Brightness.light,
      primary: resolvedPrimary,
      onPrimary: BrandTokens.actionFg,
      secondary: BrandTokens.olive,
      onSecondary: BrandTokens.creamLight,
      error: BrandTokens.action,
      onError: BrandTokens.actionFg,
      surface: BrandTokens.paper,
      onSurface: BrandTokens.ink,
      outline: BrandTokens.olive,
      outlineVariant: BrandTokens.hair,
    );

    const zero = BorderRadius.all(Radius.circular(BrandTokens.radius));
    const fieldBorder = OutlineInputBorder(
      borderRadius: zero,
      borderSide: BrandTokens.line,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'DMSans',
      colorScheme: scheme,
      scaffoldBackgroundColor: BrandTokens.bg,
      canvasColor: BrandTokens.bg,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: BrandTokens.olive,
        foregroundColor: BrandTokens.creamLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'DMSans',
          color: BrandTokens.creamLight,
          fontSize: 26,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: BrandTokens.creamLight),
      ),
      cardTheme: CardThemeData(
        color: BrandTokens.paper,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: zero,
          side: BrandTokens.hairline,
        ),
        margin: const EdgeInsets.symmetric(
          horizontal: BrandTokens.space16,
          vertical: BrandTokens.space4,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: BrandTokens.action,
          foregroundColor: BrandTokens.actionFg,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(BrandTokens.tap, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 0),
          shape: const RoundedRectangleBorder(borderRadius: zero),
          textStyle: const TextStyle(
            fontFamily: 'DMSans',
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: BrandTokens.olive,
          side: BrandTokens.line,
          minimumSize: const Size(BrandTokens.tap, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 0),
          shape: const RoundedRectangleBorder(borderRadius: zero),
          backgroundColor: Colors.transparent,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: BrandTokens.olive,
          textStyle: const TextStyle(
            fontFamily: 'DMSans',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: BrandTokens.paper,
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: zero,
          borderSide: BorderSide(color: BrandTokens.olive, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: zero,
          borderSide: BorderSide(color: BrandTokens.action, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: zero,
          borderSide: BorderSide(color: BrandTokens.action, width: 1.5),
        ),
        errorStyle: TextStyle(color: BrandTokens.action),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        labelStyle: TextStyle(color: BrandTokens.muted),
        hintStyle: TextStyle(color: BrandTokens.muted),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: BrandTokens.creamLight,
        selectedColor: BrandTokens.solaceSoft,
        disabledColor: BrandTokens.hair,
        labelStyle: const TextStyle(
          fontFamily: 'DMSans',
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          height: 1.2,
          color: BrandTokens.ink,
        ),
        secondaryLabelStyle: const TextStyle(
          fontFamily: 'DMSans',
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: BrandTokens.olive,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        showCheckmark: false,
        shape: const RoundedRectangleBorder(
          borderRadius: zero,
          side: BrandTokens.hairline,
        ),
        side: BrandTokens.hairline,
        elevation: 0,
        pressElevation: 0,
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: BrandTokens.ink,
        unselectedLabelColor: BrandTokens.muted,
        labelStyle: const TextStyle(
          fontFamily: 'DMSans',
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'DMSans',
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: BrandTokens.solace, width: 2),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: BrandTokens.paper,
        shape: RoundedRectangleBorder(
          borderRadius: zero,
          side: BrandTokens.hairline,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: BrandTokens.paper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(BrandTokens.radius),
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: BrandTokens.olive,
        contentTextStyle: TextStyle(color: BrandTokens.creamLight),
        shape: RoundedRectangleBorder(borderRadius: zero),
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: const DividerThemeData(
        color: BrandTokens.hair,
        thickness: BrandTokens.hairlineWidth,
        space: 1,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: BrandTokens.paper,
        selectedItemColor: BrandTokens.ink,
        unselectedItemColor: BrandTokens.muted,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(
          fontFamily: 'DMSans',
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'DMSans',
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          height: 1.2,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: BrandTokens.paper,
        elevation: 0,
        height: 64,
        indicatorColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'DMSans',
            fontSize: 12.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? BrandTokens.ink : BrandTokens.muted,
            decoration: active ? TextDecoration.underline : TextDecoration.none,
            decorationColor: BrandTokens.solace,
            decorationThickness: 2,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return IconThemeData(
            color: active ? BrandTokens.ink : BrandTokens.muted,
            size: 22,
          );
        }),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontFamily: 'DMSans',
          color: BrandTokens.ink,
          fontSize: 30,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: -0.3,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'DMSans',
          color: BrandTokens.ink,
          fontSize: 26,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: -0.3,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'DMSans',
          color: BrandTokens.ink,
          fontSize: 26,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          fontFamily: 'DMSans',
          color: BrandTokens.ink,
          fontSize: 24,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: 0,
        ),
        titleMedium: TextStyle(
          fontFamily: 'DMSans',
          color: BrandTokens.ink,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          height: 1.3,
          letterSpacing: 0,
        ),
        titleSmall: TextStyle(
          fontFamily: 'DMSans',
          color: BrandTokens.ink,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 1.3,
          letterSpacing: 0,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'DMSans',
          color: BrandTokens.ink,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 1.4,
          letterSpacing: 0,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'DMSans',
          color: BrandTokens.muted,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.4,
          letterSpacing: 0,
        ),
        bodySmall: TextStyle(
          fontFamily: 'DMSans',
          color: BrandTokens.muted,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          height: 1.4,
          letterSpacing: 0,
        ),
        labelLarge: TextStyle(
          fontFamily: 'DMSans',
          color: BrandTokens.ink,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: 0,
        ),
        labelMedium: TextStyle(
          fontFamily: 'DMSans',
          color: BrandTokens.ink,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          height: 1.2,
        ),
        labelSmall: TextStyle(
          fontFamily: 'DMSans',
          color: BrandTokens.muted,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          height: 1.3,
          letterSpacing: 0.8,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: BrandTokens.action,
        foregroundColor: BrandTokens.actionFg,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: zero),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BrandTokens.action
              : BrandTokens.paper,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BrandTokens.action.withValues(alpha: 0.45)
              : BrandTokens.hair,
        ),
      ),
    );
  }

  /// Kept for C8 / stored preference; app forces [ThemeMode.light] in Stage 1b.
  static ThemeData buildDark(Color primary) {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
      primary: primary,
      secondary: BrandTokens.acqua,
      surface: const Color(0xFF161C28),
      error: BrandTokens.action,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'DMSans',
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0F1521),
      canvasColor: const Color(0xFF0F1521),
      appBarTheme: AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontFamily: 'DMSans',
          color: Colors.white,
          fontSize: 26,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: -0.3,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      cardTheme: const CardThemeData(
        color: Color(0xFF161C28),
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(BrandTokens.radius)),
          side: BorderSide(color: Color(0xFF243145)),
        ),
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(56),
          shape: const RoundedRectangleBorder(borderRadius: zeroRadius),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: BorderSide(color: primary.withValues(alpha: 0.35), width: 1.2),
          minimumSize: const Size.fromHeight(56),
          shape: const RoundedRectangleBorder(borderRadius: zeroRadius),
          backgroundColor: const Color(0xFF161C28),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF161C28),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BrandTokens.radius),
          borderSide: const BorderSide(color: Color(0xFF243145)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BrandTokens.radius),
          borderSide: const BorderSide(color: Color(0xFF243145)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BrandTokens.radius),
          borderSide: BorderSide(color: primary, width: 1.8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        labelStyle: const TextStyle(color: Colors.white70),
        hintStyle: const TextStyle(color: Colors.white38),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: const Color(0xFF111827),
        selectedItemColor: primary,
        unselectedItemColor: Colors.white38,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(
          fontFamily: 'DMSans',
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          height: 1.2,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'DMSans',
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          height: 1.2,
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontFamily: 'DMSans',
          color: Colors.white,
          fontSize: 30,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: -0.3,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'DMSans',
          color: Colors.white,
          fontSize: 26,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: -0.3,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'DMSans',
          color: Colors.white,
          fontSize: 26,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          fontFamily: 'DMSans',
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
        titleMedium: TextStyle(
          fontFamily: 'DMSans',
          color: Colors.white70,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'DMSans',
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'DMSans',
          color: Colors.white70,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        bodySmall: TextStyle(
          fontFamily: 'DMSans',
          color: Colors.white54,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          fontFamily: 'DMSans',
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        labelMedium: TextStyle(
          fontFamily: 'DMSans',
          color: Colors.white,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          height: 1.2,
        ),
        labelSmall: TextStyle(
          fontFamily: 'DMSans',
          color: Colors.white70,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          height: 1.3,
          letterSpacing: 0.8,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF243145),
        thickness: 1,
        space: 1,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: zeroRadius),
      ),
    );
  }

  static ThemeData get lightTheme => buildLight(BrandTokens.action);
}

const BorderRadius zeroRadius = BorderRadius.all(Radius.circular(0));
