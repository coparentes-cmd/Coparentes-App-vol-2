import 'package:flutter/material.dart';

import '../theme/brand_tokens.dart';

/// Opaque phone bottom bar (v7): solid `--bg`, top 1 px brand line, no glass.
///
/// Keeps the bar widget type so tests and semantics stay stable.
class FloatingBottomNavShell extends StatelessWidget {
  final Widget child;

  /// Icon-only phone bar height (matches [BrandTokens.tabHeight]).
  static const double barHeight = BrandTokens.tabHeight;

  const FloatingBottomNavShell({super.key, required this.child});

  /// Space to clear the bottom nav (scroll / compose).
  ///
  /// Uses max(View padding, ambient MediaQuery.viewPadding): nested Scaffolds
  /// often zero MQ viewPadding, while tests override MediaQuery only.
  static double contentBottomInset(BuildContext context) {
    final fromView =
        MediaQueryData.fromView(View.of(context)).viewPadding.bottom;
    final fromMq = MediaQuery.viewPaddingOf(context).bottom;
    final safe = fromView > fromMq ? fromView : fromMq;
    // Solid bar sits on the bottom edge — bar + home indicator + small gap.
    return barHeight + safe + 10;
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
    return Material(
      color: BrandTokens.bg,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(
              color: BrandTokens.brand,
              width: BrandTokens.lineWidth,
            ),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: safeBottom),
          child: SizedBox(
            height: barHeight,
            child: child,
          ),
        ),
      ),
    );
  }
}
