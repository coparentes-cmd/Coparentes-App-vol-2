import 'package:flutter/material.dart';

import '../../../l10n/app_strings.dart';
import '../../../models/models.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../utils/calendar_date_utils.dart';
import '../../../widgets/animated_forward_arrow.dart';
import '../../../widgets/brand_button.dart';

/// "NAJBLIŻSZE" block: up to 3 events + "Wszystkie →" (book §6 / §8.3).
class DashboardUpcomingSection extends StatelessWidget {
  final List<CalendarEvent> events;
  final UserRole? Function(DateTime day) custodianForDay;
  final UserRole? viewerRole;
  final ValueChanged<DateTime> onOpenDay;
  final VoidCallback onOpenAll;

  const DashboardUpcomingSection({
    super.key,
    required this.events,
    required this.custodianForDay,
    this.viewerRole,
    required this.onOpenDay,
    required this.onOpenAll,
  });

  static const _monthsPl = [
    'STY',
    'LUT',
    'MAR',
    'KWI',
    'MAJ',
    'CZE',
    'LIP',
    'SIE',
    'WRZ',
    'PAŹ',
    'LIS',
    'GRU',
  ];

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
                  style: BrandText.eyebrow.copyWith(color: BrandTokens.muted),
                ),
              ),
              _UpcomingAllLink(onTap: onOpenAll),
            ],
          ),
          const SizedBox(height: BrandTokens.space12),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: BrandTokens.space16),
              child: Text(
                context.tr('Brak nadchodzących pozycji'),
                style: BrandText.s.copyWith(color: BrandTokens.muted),
              ),
            )
          else
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0)
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: BrandTokens.brand,
                ),
              _UpcomingRow(
                event: items[i],
                custodian: custodianForDay(calendarDayFrom(items[i].startDate)),
                viewerRole: viewerRole,
                onTap: () => onOpenDay(calendarDayFrom(items[i].startDate)),
              ),
            ],
        ],
      ),
    );
  }
}

class _UpcomingAllLink extends StatefulWidget {
  final VoidCallback onTap;

  const _UpcomingAllLink({required this.onTap});

  @override
  State<_UpcomingAllLink> createState() => _UpcomingAllLinkState();
}

class _UpcomingAllLinkState extends State<_UpcomingAllLink> {
  int _arrowPlay = 0;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        setState(() => _arrowPlay++);
        widget.onTap();
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: BrandTokens.tap),
        child: Align(
          alignment: Alignment.centerRight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.tr('Wszystkie'),
                style: BrandText.s.copyWith(
                  color: BrandTokens.brand,
                  fontWeight: FontWeight.w600,
                ),
              ),
              AnimatedForwardArrow(
                color: BrandTokens.brand,
                size: 16,
                playToken: _arrowPlay,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  final CalendarEvent event;
  final UserRole? custodian;
  final UserRole? viewerRole;
  final VoidCallback onTap;

  const _UpcomingRow({
    required this.event,
    required this.custodian,
    required this.viewerRole,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final local = event.startDate.toLocal();
    final dd = local.day.toString().padLeft(2, '0');
    final mon = DashboardUpcomingSection._monthsPl[local.month - 1];
    final hh = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    final yours = viewerRole != null && custodian == viewerRole;
    final dateColor = yours ? BrandTokens.brand : BrandTokens.muted;
    final place = event.location?.trim();

    return BrandListRowSurface(
      margin: const EdgeInsets.symmetric(vertical: 3),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: BrandTokens.tap),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BrandTokens.space12,
            vertical: BrandTokens.space8,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 64,
                child: Text(
                  '$dd $mon',
                  style: BrandText.xs.copyWith(
                    color: dateColor,
                    letterSpacing: 0.04 * 13,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: BrandText.m.copyWith(color: BrandTokens.ink),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: BrandTokens.space4),
                    Text(
                      place == null || place.isEmpty
                          ? '$hh:$min'
                          : '$hh:$min · $place',
                      style: BrandText.s.copyWith(color: BrandTokens.muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
