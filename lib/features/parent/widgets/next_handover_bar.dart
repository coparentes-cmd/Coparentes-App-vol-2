import 'package:flutter/material.dart';

import '../../../models/models.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import 'dashboard_start_labels.dart';

/// Next custody handover strip — data from [CalendarProvider.getNextHandover].
class NextHandoverBar extends StatelessWidget {
  final CustodySlot? handover;
  final Color accentColor;
  final VoidCallback? onTap;

  const NextHandoverBar({
    super.key,
    required this.handover,
    required this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final label = dashboardHandoverMetaLine(
      handover,
      languageCode: languageCode,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: BrandTokens.tap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                color: accentColor,
              ),
              const SizedBox(width: BrandTokens.space8),
              Expanded(
                child: Text(
                  label,
                  style: BrandText.small.copyWith(color: BrandTokens.muted),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
