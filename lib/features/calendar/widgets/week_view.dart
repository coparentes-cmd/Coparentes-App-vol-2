import 'package:flutter/material.dart';

import '../../../../models/models.dart';
import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';
import '../../../../utils/demo_time.dart';
import '../calendar_helpers.dart';
import 'package:coparentes/l10n/app_strings.dart';

/// Seven stacked day rows for the focused week. Whole row opens the day panel.
class CalendarWeekView extends StatelessWidget {
  final DateTime focusedDay;
  final DateTime selectedDay;
  final List<CustodySlot> Function(DateTime day) getSlotsForDay;
  final List<CalendarEvent> Function(DateTime day) getEventsForDay;
  final ValueChanged<DateTime> onDaySelected;
  final VoidCallback? onPreviousWeek;
  final VoidCallback? onNextWeek;
  final VoidCallback? onTodayPressed;

  const CalendarWeekView({
    super.key,
    required this.focusedDay,
    required this.selectedDay,
    required this.getSlotsForDay,
    required this.getEventsForDay,
    required this.onDaySelected,
    this.onPreviousWeek,
    this.onNextWeek,
    this.onTodayPressed,
  });

  @override
  Widget build(BuildContext context) {
    final days = weekDaysContaining(focusedDay);
    final today = DemoTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BrandTokens.space4,
            BrandTokens.space8,
            BrandTokens.space8,
            BrandTokens.space8,
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                tooltip: context.tr('Poprzedni tydzień'),
                onPressed: onPreviousWeek,
                color: BrandTokens.ink,
              ),
              Expanded(
                child: Text(
                  weekRangeLabel(days),
                  textAlign: TextAlign.center,
                  style: BrandText.hero.copyWith(
                    color: BrandTokens.ink,
                    fontSize: 22,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                tooltip: context.tr('Następny tydzień'),
                onPressed: onNextWeek,
                color: BrandTokens.ink,
              ),
              if (onTodayPressed != null)
                TextButton(
                  onPressed: onTodayPressed,
                  style: TextButton.styleFrom(
                    foregroundColor: BrandTokens.action,
                    minimumSize: const Size(BrandTokens.tap, BrandTokens.tap),
                  ),
                  child: Text(
                    context.tr('Dziś'),
                    style: BrandText.button.copyWith(color: BrandTokens.action),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: BrandTokens.gutter),
            itemCount: days.length,
            separatorBuilder: (_, __) => const SizedBox(height: BrandTokens.space4),
            itemBuilder: (context, index) {
              final day = days[index];
              final slots = getSlotsForDay(day);
              final events = getEventsForDay(day);
              final isToday = day.year == today.year &&
                  day.month == today.month &&
                  day.day == today.day;
              final isSelected = day.year == selectedDay.year &&
                  day.month == selectedDay.month &&
                  day.day == selectedDay.day;
              return _WeekDayRow(
                day: day,
                slots: slots,
                events: events,
                isToday: isToday,
                isSelected: isSelected,
                onTap: () => onDaySelected(day),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _WeekDayRow extends StatelessWidget {
  final DateTime day;
  final List<CustodySlot> slots;
  final List<CalendarEvent> events;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  const _WeekDayRow({
    required this.day,
    required this.slots,
    required this.events,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final slot = slots.isNotEmpty ? slots.first : null;
    final isParentA = slot?.custodian == UserRole.parentA;
    final softFill = slot == null
        ? BrandTokens.bg
        : (isParentA ? BrandTokens.parentASoft : BrandTokens.parentB);
    final parentLabel = slot == null
        ? null
        : (isParentA ? context.tr('Mama') : context.tr('Tata'));
    final parentStrong =
        isParentA ? BrandTokens.parentA : BrandTokens.parentB;
    final parentFg =
        isParentA ? BrandTokens.creamLight : BrandTokens.olive;

    final eventLabels = events.take(3).map((e) => e.title).toList();
    if (events.length > 3) {
      eventLabels.add('+${events.length - 3}');
    }

    return Semantics(
      button: true,
      selected: isSelected,
      label: [
        '${weekdayShortLabel(day)} ${day.day}',
        if (parentLabel != null) parentLabel,
        if (events.isNotEmpty) eventCountTagLabel(events.length),
      ].join(', '),
      child: Material(
        color: softFill,
        child: InkWell(
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected
                    ? BrandTokens.accent
                    : isToday
                        ? BrandTokens.brand
                        : BrandTokens.lineColor,
                width: isSelected ? 3 : (isToday ? 2 : 1),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: BrandTokens.space12,
                vertical: BrandTokens.space12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 96,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${day.day}',
                          style: BrandText.dateL.copyWith(
                            color: BrandTokens.olive,
                            fontSize: 28,
                          ),
                        ),
                        Text(
                          weekdayShortLabel(day),
                          style: BrandText.small.copyWith(
                            color: BrandTokens.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (parentLabel != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            color: parentStrong,
                            child: Text(
                              parentLabel.toUpperCase(),
                              style: BrandText.tag.copyWith(color: parentFg),
                            ),
                          ),
                        if (eventLabels.isNotEmpty) ...[
                          const SizedBox(height: BrandTokens.space8),
                          ...eventLabels.map(
                            (label) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: BrandTokens.space4,
                              ),
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: BrandText.small.copyWith(
                                  color: BrandTokens.ink,
                                ),
                              ),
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
        ),
      ),
    );
  }
}
