import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/api/app_api_client.dart';
import '../../../../models/models.dart';
import '../../../../providers/app_provider.dart';
import '../../../../providers/calendar_provider.dart';
import '../../../../theme/app_theme.dart';
import '../../../../theme/brand_tokens.dart';
import '../../../../utils/calendar_date_utils.dart';
import '../../../../widgets/common_widgets.dart';
import '../../../../widgets/parent_tab_scaffold.dart';
import '../../../../widgets/google_style_month_calendar.dart';
import '../../../../widgets/custody_schedule_wizard.dart';

import 'legend_item.dart';
import 'selected_day_card.dart';
import 'swap_date_row.dart';
import 'add_event_sheet.dart';
import 'swap_request_sheet.dart';
import 'swap_reject_sheet.dart';
import 'schedule_setup_banner.dart';
import 'pending_schedule_banner.dart';
import 'schedule_request_card.dart';
import 'exception_request_card.dart';
import 'day_action_buttons.dart';
import 'exception_request_sheet.dart';
import 'package:coparentes/l10n/app_strings.dart';

class SwapCard extends StatelessWidget {
  final SwapRequest swap;
  final bool isMyRequest;
  final bool canRespond;
  final bool keyboardAcceptAutofocus;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const SwapCard({
    required this.swap,
    required this.isMyRequest,
    required this.canRespond,
    this.keyboardAcceptAutofocus = false,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isMyRequest
                              ? context.tr('Twój wniosek')
                              : '${context.tr('Wniosek od')} ${swap.requesterName}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      StatusChip(
                        label: context.tr(swap.statusLabel),
                        color: swap.statusColor,
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  SwapDateRow(
                    label: context.tr('Oryginalny dzień'),
                    date: swap.originalDate,
                    icon: Icons.event,
                    color: AppTheme.errorColor,
                  ),
                  SizedBox(height: 6),
                  SwapDateRow(
                    label: context.tr('Proponowany dzień'),
                    date: swap.proposedDate,
                    icon: Icons.event_available,
                    color: AppTheme.successColor,
                  ),
                  if (swap.reason != null) ...[
                    SizedBox(height: 10),
                    Text(
                      '${context.tr('Powód')}: ${swap.reason}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  if (swap.responseNote != null) ...[
                    SizedBox(height: 8),
                    Text(
                      '${context.tr('Odpowiedź')}: ${swap.responseNote}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                  if (isMyRequest && swap.status == SwapStatus.pending) ...[
                    SizedBox(height: 10),
                    Text(context.tr('Oczekuje na decyzję drugiego rodzica.'),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (canRespond) ...[
              SizedBox(width: 12),
              EnterAcceptScope(
                onAccept: onAccept,
                autofocus: keyboardAcceptAutofocus,
                child: SizedBox(
                  width: 108,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ElevatedButton(
                        onPressed: onAccept,
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successColor,
                          minimumSize: const Size.fromHeight(BrandTokens.tap),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
              shape: RoundedRectangleBorder(borderRadius: BrandTokens.buttonBorderRadius),
              ),
                        child: Text(context.tr('Akceptuj'),
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: onReject,
                        style: OutlinedButton.styleFrom(foregroundColor: AppTheme.errorColor,
                          side: const BorderSide(color: AppTheme.errorColor),
                          minimumSize: const Size.fromHeight(BrandTokens.tap),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
              shape: RoundedRectangleBorder(borderRadius: BrandTokens.buttonBorderRadius),
              ),
                        child: Text(context.tr('Odrzuć'),
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
