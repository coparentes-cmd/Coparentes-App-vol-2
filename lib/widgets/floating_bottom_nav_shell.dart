import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/brand_tokens.dart';

/// Floating translucent bar around the parent phone bottom nav (no frost blur).
///
/// Keeps the bar widget type so tests and semantics stay stable.
class FloatingBottomNavShell extends StatelessWidget {
  final Widget child;

  const FloatingBottomNavShell({super.key, required this.child});

  /// Space to clear the floating nav capsule (scroll / compose).
  ///
  /// Reads the physical home-indicator inset from [View], not ambient
  /// [MediaQuery.viewPadding] — nested Scaffolds / extendBody often zero
  /// viewPadding.bottom, which left compose sitting under this capsule.
  static double contentBottomInset(BuildContext context) {
    final safe =
        MediaQueryData.fromView(View.of(context)).viewPadding.bottom;
    // Icon-only bar ([BrandTokens.tabHeight]) + capsule margin + gap above.
    return BrandTokens.tabHeight + AppSpace.navMargin + safe + 28;
  }

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.navMargin,
        0,
        AppSpace.navMargin,
        AppSpace.navMargin + safeBottom,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: BrandTokens.paper.withValues(alpha: 0.28),
          borderRadius: BorderRadius.zero,
          border: Border.all(
            color: BrandTokens.brand.withValues(alpha: 0.35),
            width: BrandTokens.lineWidth,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: child,
        ),
      ),
    );
  }
}
