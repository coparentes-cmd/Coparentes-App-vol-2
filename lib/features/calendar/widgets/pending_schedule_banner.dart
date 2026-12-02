import 'package:flutter/material.dart';

import '../../../../models/models.dart';
import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';
import '../../../../widgets/common_widgets.dart';

import '../calendar_helpers.dart';
import 'package:coparentes/l10n/app_strings.dart';

class PendingScheduleBanner extends StatelessWidget {
  final CustodySchedule schedule;
  final bool canRespond;
  final bool keyboardAcceptAutofocus;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const PendingScheduleBanner({
    required this.schedule,
    required this.canRespond,
    this.keyboardAcceptAutofocus = false,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        BrandTokens.gutter,
        BrandTokens.space8,
        BrandTokens.gutter,
        0,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: BrandTokens.solaceSoft,
          border: Border.all(color: BrandTokens.lineColor),
        ),
        child: Padding(
          padding: const EdgeInsets.all(BrandTokens.space12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                canRespond
                    ? context.tr('Propozycja grafiku do akceptacji')
                    : context.tr('Grafik oczekuje na akceptację'),
                style: BrandText.bodyStrong.copyWith(color: BrandTokens.ink),
              ),
              const SizedBox(height: BrandTokens.space4),
              Text(
                schedule.endDate != null
                    ? '${schedule.patternLabel} · ${formatScheduleRange(schedule)}'
                    : '${schedule.patternLabel} · start ${schedule.startDate.day}.${schedule.startDate.month}.${schedule.startDate.year}',
                style: BrandText.small.copyWith(color: BrandTokens.muted),
              ),
              if (canRespond) ...[
                const SizedBox(height: BrandTokens.space12),
                EnterAcceptScope(
                  onAccept: onAccept,
                  autofocus: keyboardAcceptAutofocus,
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: BrandTokens.tap,
                          child: OutlinedButton(
                            onPressed: onReject,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: BrandTokens.olive,
                              side: BrandTokens.line,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(BrandTokens.radius),
                                ),
                              ),
                            ),
                            child: Text(context.tr('Odrzuć')),
                          ),
                        ),
                      ),
                      const SizedBox(width: BrandTokens.space12),
                      Expanded(
                        child: SizedBox(
                          height: BrandTokens.tap,
                          child: FilledButton(
                            onPressed: onAccept,
                            style: FilledButton.styleFrom(
                              backgroundColor: BrandTokens.action,
                              foregroundColor: BrandTokens.creamLight,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(BrandTokens.radius),
                                ),
                              ),
                            ),
                            child: Text(context.tr('Akceptuj')),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}