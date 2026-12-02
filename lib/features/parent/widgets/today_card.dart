import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_strings.dart';
import '../../../l10n/locale_policy.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';

/// Compact Today header: date and custody — kept for reuse; Start band owns the
/// F-v3 eyebrow/heading in [DashboardHome].
class TodayCard extends StatelessWidget {
  final DateTime date;
  final Color roleColor;
  final String? custodyLabel;
  final VoidCallback onTap;

  const TodayCard({
    super.key,
    required this.date,
    required this.roleColor,
    this.custodyLabel,
    required this.onTap,
  });

  String _dateLabel(BuildContext context) {
    final locale = dateFormattingLocale(Localizations.localeOf(context));
    final weekday = DateFormat('EEEE', locale).format(date);
    final dayMonth = DateFormat('d MMM', locale).format(date);
    return '$weekday · $dayMonth';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BrandTokens.highlight,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: BrandTokens.tap),
          child: Padding(
            padding: const EdgeInsets.all(BrandTokens.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.event, color: roleColor, size: 20),
                    const SizedBox(width: BrandTokens.space8),
                    Flexible(
                      child: Text(
                        '${context.tr('Dziś')} · ${_dateLabel(context)}',
                        style: BrandText.bodyStrong.copyWith(color: roleColor),
                      ),
                    ),
                  ],
                ),
                if (custodyLabel != null) ...[
                  const SizedBox(height: BrandTokens.space8),
                  Row(
                    children: [
                      Icon(
                        Icons.home,
                        color: roleColor.withValues(alpha: 0.7),
                        size: 16,
                      ),
                      const SizedBox(width: BrandTokens.space8),
                      Text(
                        '${context.tr('Opieka')}: ${context.tr(custodyLabel!)}',
                        style: BrandText.small.copyWith(
                          color: BrandTokens.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
