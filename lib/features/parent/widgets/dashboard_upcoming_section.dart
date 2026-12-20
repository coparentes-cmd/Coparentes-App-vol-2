import 'package:flutter/material.dart';

import '../../../l10n/app_strings.dart';
import '../../../models/models.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../utils/calendar_date_utils.dart';
import '../../../widgets/animated_forward_arrow.dart';
import '../../../widgets/brand_button.dart';

/// "NAJBLIŻSZE" block: up to 3 events + "Wszystkie →" (book §6 / §8.3 / v7).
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
          const SizedBox(height: BrandTokens.space8),
          // Legenda kolorów rodziców (v7) — stałe Mama/Tata, bez „Ty”.
          Wrap(
            spacing: BrandTokens.space16,
            runSpacing: BrandTokens.space4,
            children: [
              _ParentLegendSwatch(
                color: BrandTokens.calendarFillA,
                label: context.tr('Mama'),
              ),
              _ParentLegendSwatch(
                color: BrandTokens.calendarFillB,
                label: context.tr('Tata'),
              ),
            ],
          ),
          const SizedBox(height: BrandTokens.space12),
          if (items.isEmpty)
            Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: BrandTokens.space16),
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

class _ParentLegendSwatch extends StatelessWidget {
  final Color color;
  final String label;

  const _ParentLegendSwatch({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: BrandTokens.brand, width: 1),
            ),
            child: const SizedBox(width: 12, height: 12),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: BrandText.s.copyWith(color: BrandTokens.muted),
        ),
      ],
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
    final mon = DashboardUpcomingSection._monthsPl[local.month - 1];
    final hh = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    final place = event.location?.trim();
    final isParentA = custodian == UserRole.parentA;
    final tileColor = custodian == null
        ? BrandTokens.bg
        : (isParentA ? BrandTokens.calendarFillA : BrandTokens.calendarFillB);
    // Osoba odpowiedzialna: tekst teal (bez plakietek). Viewer = „Ty”.
    final whoLabel = custodian == null
        ? null
        : (viewerRole != null && custodian == viewerRole
            ? context.tr('Ty')
            : (isParentA ? context.tr('Mama') : context.tr('Tata')));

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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ExcludeSemantics(
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 40,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tileColor,
                    borderRadius: BorderRadius.circular(BrandTokens.radiusTile),
                    border: Border.all(
                      color: BrandTokens.ink,
                      width: BrandTokens.hairlineWidth,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${local.day}',
                        style: BrandText.hero.copyWith(
                          color: BrandTokens.ink,
                          fontSize: 17,
                          fontWeight: FontWeight.w400,
                          fontVariations: const [
                            FontVariation('opsz', 17),
                            FontVariation('wght', 400),
                          ],
                          height: 1.0,
                        ),
                      ),
                      Text(
                        mon,
                        style: BrandText.xs.copyWith(
                          color: BrandTokens.ink,
                          fontSize: 10,
                          letterSpacing: 0.06 * 10,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: BrandTokens.space12),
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
                    if (whoLabel != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        whoLabel,
                        style: BrandText.s.copyWith(
                          color: BrandTokens.brand,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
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
