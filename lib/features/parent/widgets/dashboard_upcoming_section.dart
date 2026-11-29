import 'package:flutter/material.dart';

import '../../../l10n/app_strings.dart';
import '../../../models/models.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../utils/calendar_date_utils.dart';

/// "NAJBLIŻSZE" block: up to 3 events + "Wszystkie".
class DashboardUpcomingSection extends StatelessWidget {
  final List<CalendarEvent> events;
  final UserRole? Function(DateTime day) custodianForDay;
  final ValueChanged<DateTime> onOpenDay;
  final VoidCallback onOpenAll;

  const DashboardUpcomingSection({
    super.key,
    required this.events,
    required this.custodianForDay,
    required this.onOpenDay,
    required this.onOpenAll,
  });

  @override
  Widget build(BuildContext context) {
    final items = events.take(3).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        BrandTokens.gutter,
        BrandTokens.space24,
        BrandTokens.gutter,
        BrandTokens.space8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('NAJBLIŻSZE'),
                  style: BrandText.eyebrow.copyWith(color: BrandTokens.gold),
                ),
              ),
              InkWell(
                onTap: onOpenAll,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: BrandTokens.tap),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${context.tr('Wszystkie')} →',
                      style: BrandText.bodyStrong.copyWith(
                        color: BrandTokens.olive,
                        decoration: TextDecoration.underline,
                        decorationColor: BrandTokens.olive,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Container(
            height: BrandTokens.lineWidth,
            color: BrandTokens.olive,
            margin: const EdgeInsets.only(top: BrandTokens.space8),
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: BrandTokens.space16),
              child: Text(
                context.tr('Brak nadchodzących pozycji'),
                style: BrandText.small.copyWith(color: BrandTokens.muted),
              ),
            )
          else
            for (final event in items)
              _UpcomingRow(
                event: event,
                custodian: custodianForDay(calendarDayFrom(event.startDate)),
                onTap: () => onOpenDay(calendarDayFrom(event.startDate)),
              ),
        ],
      ),
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  final CalendarEvent event;
  final UserRole? custodian;
  final VoidCallback onTap;

  const _UpcomingRow({
    required this.event,
    required this.custodian,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final local = event.startDate.toLocal();
    final dd = local.day.toString().padLeft(2, '0');
    final mm = local.month.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    final dateBg = custodian == UserRole.parentB
        ? BrandTokens.headerParentB
        : BrandTokens.headerParentA;
    final dateFg = custodian == UserRole.parentB
        ? BrandTokens.ink
        : BrandTokens.parentA;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: BrandTokens.tap),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: BrandTokens.space12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  color: dateBg,
                  child: Text(
                    '$dd.$mm',
                    style: BrandText.tag.copyWith(color: dateFg),
                  ),
                ),
                const SizedBox(width: BrandTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: BrandText.item.copyWith(color: BrandTokens.olive),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: BrandTokens.space2),
                      Text(
                        '$hh:$min',
                        style: BrandText.small.copyWith(color: BrandTokens.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
