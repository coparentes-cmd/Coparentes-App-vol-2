import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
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
      floatingActionButton: floatingActionButton,
      body: AppContentShell(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                sideInset,
                topPadding + topGap,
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
                            borderRadius: BorderRadius.circular(
                              BrandTokens.radius,
                            ),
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
            const SizedBox(height: AppSpace.sm),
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

/// Compact action on the parent tab header (square, right side).
class ParentHeaderActionButton extends StatelessWidget {
  static const Color buttonColor = BrandTokens.ink;

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final bool prominent;

  const ParentHeaderActionButton({
    super.key,
    required this.label,
    required this.icon,
    this.onPressed,
    this.backgroundColor,
    this.prominent = false,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedBg = backgroundColor ?? BrandTokens.paper.withValues(alpha: 0.55);
    // ignore: deprecated_member_use_from_same_package
    final brandFill = backgroundColor == AppTheme.purpleColor ||
        // ignore: deprecated_member_use_from_same_package
        backgroundColor == AppTheme.primaryTeal ||
        // ignore: deprecated_member_use_from_same_package
        backgroundColor == AppTheme.coralColor ||
        backgroundColor == BrandTokens.action ||
        backgroundColor == BrandTokens.gold;
    final iconColor =
        brandFill ? AppTheme.onBrandFill(backgroundColor!) : BrandTokens.ink;

    // `prominent` kept for call-site compatibility; square actions are uniform.
    final _ = prominent;

    final button = Material(
      color: resolvedBg,
      borderRadius: BorderRadius.circular(BrandTokens.radius),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(BrandTokens.radius),
        child: SizedBox(
          width: BrandTokens.tap,
          height: BrandTokens.tap,
          child: Icon(icon, size: 22, color: iconColor),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Center(
        child: Tooltip(
          message: label,
          child: button,
        ),
      ),
    );
  }
}
