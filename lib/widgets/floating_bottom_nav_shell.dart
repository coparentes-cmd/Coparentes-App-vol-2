import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/brand_tokens.dart';

/// Floating translucent bar around the parent phone bottom nav (no frost blur).
///
/// Keeps the bar widget type so tests and semantics stay stable.
class FloatingBottomNavShell extends StatelessWidget {
  final Widget child;

  /// Icon-only phone bar height (matches [BrandTokens.tabHeight]).
  static const double barHeight = BrandTokens.tabHeight;

  const FloatingBottomNavShell({super.key, required this.child});

  /// Space to clear the floating nav capsule (scroll / compose).
  ///
  /// Uses max(View padding, ambient MediaQuery.viewPadding): nested Scaffolds
  /// often zero MQ viewPadding, while tests override MediaQuery only.
  static double contentBottomInset(BuildContext context) {
    final fromView =
        MediaQueryData.fromView(View.of(context)).viewPadding.bottom;
    final fromMq = MediaQuery.viewPaddingOf(context).bottom;
    final safe = fromView > fromMq ? fromView : fromMq;
    // Capsule: bar + bottom margin under pill + home indicator + small gap.
    return barHeight + AppSpace.navMargin + safe + 10;
  }

  /// Bottom padding under the chat compose / countdown bar.
  ///
  /// When the keyboard is open the parent [Scaffold] already sits the body
  /// above the keyboard (and may hide the floating nav). Reserving the full
  /// [contentBottomInset] again pushes the compose field toward the top —
  /// the opposite of WhatsApp. Use zero clearance while [viewInsets] > 0.
  static double composeBottomClearance(BuildContext context) {
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      return 0;
    }
    return contentBottomInset(context);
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
          borderRadius: BrandTokens.buttonBorderRadius,
          border: Border.all(
            color: BrandTokens.brand.withValues(alpha: 0.35),
            width: BrandTokens.lineWidth,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: SizedBox(
            height: barHeight,
            child: child,
          ),
        ),
      ),
    );
  }
}
