import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/layout_utils.dart';
import 'floating_bottom_nav_shell.dart';
import 'package:coparentes/l10n/app_strings.dart';
import '../theme/brand_tokens.dart';

/// Same outer padding/height envelope as [MessageComposeBar] so swapping
/// them during the high-conflict send delay does not jump the layout.
class MessageSendCountdownBar extends StatelessWidget {
  final int secondsRemaining;
  final VoidCallback onCancel;

  /// Total length of the countdown window (for progress = remaining / total).
  final int totalSeconds;

  /// Call-site parity with [MessageComposeBar.childPanelChrome] (send styling).
  /// Clearance always matches floating bottom nav on phone.
  // ignore: unused_field
  final bool childPanelChrome;

  const MessageSendCountdownBar({
    super.key,
    required this.secondsRemaining,
    required this.onCancel,
    this.totalSeconds = 5,
    this.childPanelChrome = false,
  });

  @override
  Widget build(BuildContext context) {
    final total = totalSeconds <= 0 ? 5 : totalSeconds;
    final progress = (secondsRemaining / total).clamp(0.0, 1.0);

    // Match [MessageComposeBar] bottom clearance under floating nav.
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final bottomClearance = isExpandedBreakpoint(context)
        ? safeBottom
        : FloatingBottomNavShell.composeBottomClearance(context);
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: AppTheme.dividerColor, width: 0.5),
        ),
      ),
      padding: EdgeInsets.fromLTRB(12, 10, 12, 10 + bottomClearance),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.tr('Wysyłanie za {sekundy}s...').replaceAll(
                  '{sekundy}',
                  '$secondsRemaining',
                ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BrandTokens.buttonBorderRadius,
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: AppTheme.dividerColor,
              color: AppTheme.primaryTeal,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: BrandTokens.tap,
            child: OutlinedButton(
              onPressed: onCancel,
              style: OutlinedButton.styleFrom(foregroundColor: AppTheme.errorColor,
                side: const BorderSide(color: AppTheme.errorColor),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(borderRadius: BrandTokens.buttonBorderRadius),
              ),
              child: Text(
                context.tr('Anuluj wysyłanie'),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
