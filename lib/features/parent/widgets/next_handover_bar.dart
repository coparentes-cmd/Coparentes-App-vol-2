import 'package:flutter/material.dart';

import '../../../models/models.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import 'dashboard_start_labels.dart';

/// Two-line handover block (book §6 / §8.3) under the Start hero.
class NextHandoverBar extends StatelessWidget {
  final CustodySlot? handover;
  final String? whoFirstName;
  final Color foreground;
  final Color labelColor;
  final VoidCallback? onTap;

  const NextHandoverBar({
    super.key,
    required this.handover,
    this.whoFirstName,
    required this.foreground,
    required this.labelColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final primary = dashboardHandoverPrimaryLine(
      handover,
      languageCode: languageCode,
    );
    final secondary = dashboardHandoverPlaceWhoLine(
      handover: handover,
      whoFirstName: whoFirstName,
      languageCode: languageCode,
    );
    if (primary == null && secondary == null) {
      return const SizedBox.shrink();
    }

    // Split "Przekazanie · date" so the date can be weight 700.
    final primaryParts = primary?.split(' · ');
    final primaryLabel =
        primaryParts != null && primaryParts.length >= 2 ? primaryParts.first : null;
    final primaryDate = primaryParts != null && primaryParts.length >= 2
        ? primaryParts.sublist(1).join(' · ')
        : primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: BrandTokens.tap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (primary != null)
                Text.rich(
                  TextSpan(
                    children: [
                      if (primaryLabel != null) ...[
                        TextSpan(
                          text: '$primaryLabel · ',
                          style: BrandText.s.copyWith(color: labelColor),
                        ),
                        TextSpan(
                          text: primaryDate,
                          style: BrandText.s.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ] else
                        TextSpan(
                          text: primary,
                          style: BrandText.s.copyWith(color: labelColor),
                        ),
                    ],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              if (secondary != null) ...[
                const SizedBox(height: BrandTokens.space4),
                Text(
                  secondary,
                  style: BrandText.s.copyWith(color: labelColor),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
