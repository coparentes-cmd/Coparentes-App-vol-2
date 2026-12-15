import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/brand_tokens.dart';
import '../utils/layout_utils.dart';
import 'app_content_shell.dart';

/// Shared inset header for parent bottom-nav tabs — matches content width.
class ParentTabScaffold extends StatelessWidget {
  static const horizontalInset = AppSpace.screenHorizontal;
  static const topInset = 8.0;
  static const borderRadius = BrandTokens.radius;
  static const toolbarHeight = kToolbarHeight;
  static const tabBarHeight = 48.0;

  final Widget? header;
  final double headerHeight;
  final String? title;
  final List<Widget>? actions;
  final TabBar? tabBar;
  final Color? headerColor;
  final Widget body;
  final Widget? floatingActionButton;

  /// Extra gap between the status bar and the header card (default none).
  final double extraTopGap;

  /// Odstęp między belką nagłówka a body (domyślnie [AppSpace.sm]).
  final double headerBodyGap;

  const ParentTabScaffold({
    super.key,
    this.header,
    this.headerHeight = toolbarHeight,
    this.title,
    this.actions,
    this.tabBar,
    this.headerColor,
    required this.body,
    this.floatingActionButton,
    this.extraTopGap = 0,
    this.headerBodyGap = AppSpace.sm,
  }) : assert(header != null || title != null);

  @override
  Widget build(BuildContext context) {
    // Default light card header for Czat/Finanse/Dokumenty/etc.
    // Dark `#115A51` (`headerParentA`) is Start-only (custody with viewer); T3.
    final color = headerColor ?? BrandTokens.headerParentB;
    final topPadding = MediaQuery.paddingOf(context).top;
    final sideInset = parentTabHeaderHorizontalInset(context);
    final topGap = parentTabHeaderTopInset(context);
    final resolvedHeaderHeight =
        parentTabResolvedHeaderHeight(context, headerHeight);
    final resolvedTabBarHeight = parentTabResolvedTabBarHeight(context);
    final headerRadius =
        BorderRadius.circular(borderRadius);

    return Scaffold(
      backgroundColor: BrandTokens.bg,
      // Bez scale/slide przy zmianie zakładki (IndexedStack: null → FAB).
      floatingActionButtonAnimator: FloatingActionButtonAnimator.noAnimation,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButton == null
          ? null
          : FloatingActionButtonLocation.endFloat,
      body: AppContentShell(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                sideInset,
                topPadding + topGap + extraTopGap,
                sideInset,
                0,
              ),
              child: Material(
                color: color,
                borderRadius: headerRadius,
                clipBehavior: Clip.antiAlias,
                elevation: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: resolvedHeaderHeight,
                      child: header ??
                          AppBar(
                            primary: false,
                            automaticallyImplyLeading: false,
                            elevation: 0,
                            scrolledUnderElevation: 0,
                            backgroundColor: Colors.transparent,
                            foregroundColor: BrandTokens.ink,
                            toolbarHeight: resolvedHeaderHeight,
                            title: Text(
                              title!,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(color: BrandTokens.ink),
                            ),
                            actions: actions,
                          ),
                    ),
                    if (tabBar != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: BrandTokens.paper.withValues(alpha: 0.35),
                            borderRadius: BrandTokens.buttonBorderRadius,
                            border: const Border.fromBorderSide(
                              BrandTokens.hairline,
                            ),
                          ),
                          child: SizedBox(
                            height: resolvedTabBarHeight,
                            child: Material(
                              color: Colors.transparent,
                              child: tabBar!,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: headerBodyGap),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// Default header height when a screen has tabs under the title row.
double parentTabbedHeaderHeight() =>
    ParentTabScaffold.toolbarHeight + ParentTabScaffold.tabBarHeight;

/// Label (+ optional badge) for header [TabBar] pills.
///
/// Selected: bold ink + solace underline via [TabBarTheme]; label colours set
/// explicitly for web reliability.
class ParentHeaderTabLabel extends StatelessWidget {
  final String label;
  final bool selected;
  final int badgeCount;

  const ParentHeaderTabLabel({
    super.key,
    required this.label,
    required this.selected,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? BrandTokens.ink : BrandTokens.muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'DMSans',
            fontSize: 14,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: color,
            decoration: selected ? TextDecoration.underline : TextDecoration.none,
            decorationColor: BrandTokens.solace,
            decorationThickness: 2,
          ),
        ),
        if (badgeCount > 0) ...[
          const SizedBox(width: 4),
          Container(
            width: 16,
            height: 16,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? BrandTokens.action : BrandTokens.paper,
              shape: BoxShape.circle,
              border: selected
                  ? null
                  : const Border.fromBorderSide(BrandTokens.hairline),
            ),
            child: Text(
              '$badgeCount',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                height: 1.1,
                fontWeight: FontWeight.bold,
                color: selected ? BrandTokens.actionFg : BrandTokens.action,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Header primary action as visible text (not a lone "+").
///
/// Brand: Hanken 600 / 15 px, teal [BrandTokens.action], tap ≥ 44 px, radius 0.
class ParentHeaderActionButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  /// Kept for call-site compatibility; visual is text-only (no icon tile).
  final IconData? icon;
  final Color? backgroundColor;
  final bool prominent;

  /// Text colour; default brand teal. Use cream on dark calendar headers.
  final Color? foregroundColor;

  const ParentHeaderActionButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.backgroundColor,
    this.prominent = false,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    // Call-site compatibility — square/purple tiles retired in favour of text CTA.
    final _ = (icon, backgroundColor, prominent);
    final color = foregroundColor ?? BrandTokens.action;

    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Center(
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: color,
            disabledForegroundColor: color.withValues(alpha: 0.4),
            minimumSize: const Size(BrandTokens.tap, BrandTokens.tap),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BrandTokens.buttonBorderRadius,
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontFamily: 'HankenGrotesk',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                  color: color,
                ),
          ),
        ),
      ),
    );
  }
}
