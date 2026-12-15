import 'package:flutter/material.dart';

import '../../../../models/models.dart';
import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';
import '../../../../utils/demo_time.dart';
import '../../../../widgets/google_style_month_calendar.dart';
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

  /// Opcjonalna legenda (Mama/Tata) w rzędzie z przyciskiem „Dziś”.
  final Widget? legend;

  const CalendarWeekView({
    super.key,
    this.legend,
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
        CalendarPeriodNavRow(
          label: weekRangeLabel(days),
          previousTooltip: context.tr('Poprzedni tydzień'),
          nextTooltip: context.tr('Następny tydzień'),
          onPrevious: onPreviousWeek ?? () {},
          onNext: onNextWeek ?? () {},
        ),
        CalendarLegendTodayRow(
          legend: legend,
          onTodayPressed: onTodayPressed,
        ),
        Expanded(
          child: ListView.separated(
            // Bez sprężystego odbicia przy przewijaniu.
            physics: const ClampingScrollPhysics(),
            // Dolny odstęp = wysokość paska nawigacji + bezpieczny obszar
            // (MediaQuery z Scaffold), żeby niedziela i dolna linia były
            // w pełni widoczne po przewinięciu do końca.
            padding: EdgeInsets.fromLTRB(
              BrandTokens.gutter,
              0,
              BrandTokens.gutter,
              MediaQuery.paddingOf(context).bottom + BrandTokens.space16,
            ),
            itemCount: days.length,
            separatorBuilder: (_, __) => const Divider(
              height: 1,
              thickness: 1,
              color: BrandTokens.lineColor,
            ),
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
              const edge = BorderSide(color: BrandTokens.lineColor, width: 1);
              final row = _WeekDayRow(
                day: day,
                slots: slots,
                events: events,
                isToday: isToday,
                isSelected: isSelected,
                onTap: () => onDaySelected(day),
              );
              // Zewnętrzne linie: nad pierwszym i pod ostatnim dniem tygodnia.
              return DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: Border(
                    top: index == 0 ? edge : BorderSide.none,
                    bottom: index == days.length - 1 ? edge : BorderSide.none,
                  ),
                ),
                child: row,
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
    final parentLabel = slot == null
        ? null
        : (isParentA ? context.tr('Mama') : context.tr('Tata'));
    // Mały kwadracik w kolorze rodzica (jak w siatce miesiąca i legendzie).
    final parentSwatch =
        isParentA ? BrandTokens.calendarFillA : BrandTokens.calendarFillB;

    final dayLabel = isToday
        ? '${weekdayShortLabel(day)} · ${context.tr('Dziś')}'
        : weekdayShortLabel(day);

    return Semantics(
      button: true,
      selected: isSelected,
      label: [
        '${weekdayShortLabel(day)} ${day.day}',
        if (isToday) context.tr('Dziś'),
        if (parentLabel != null) parentLabel,
        if (events.isNotEmpty) eventCountTagLabel(events.length),
      ].join(', '),
      child: Material(
        color: slot == null ? BrandTokens.bg : parentSwatch,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BrandTokens.space12,
                    vertical: BrandTokens.space12,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 72,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${day.day}',
                              style: BrandText.hero.copyWith(
                                color: isToday
                                    ? BrandTokens.brand
                                    : BrandTokens.ink,
                                fontSize: 26,
                                fontWeight: isToday
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                fontVariations: [
                                  const FontVariation('opsz', 26),
                                  FontVariation('wght', isToday ? 700 : 400),
                                ],
                                height: 1.1,
                              ),
                            ),
                            Text(
                              dayLabel.toUpperCase(),
                              style: BrandText.xs.copyWith(
                                color: BrandTokens.muted,
                                letterSpacing: 0.08 * 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: BrandTokens.space12),
                      Expanded(
                        child: events.isEmpty
                            ? Text(
                                context.tr('Brak wydarzeń na dziś'),
                                style: BrandText.s.copyWith(
                                  color: BrandTokens.muted,
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (final event in events.take(3))
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: BrandTokens.space4,
                                      ),
                                      child: Row(
                                        children: [
                                          const ExcludeSemantics(
                                            child: SizedBox(
                                              width: 6,
                                              height: 6,
                                              child: DecoratedBox(
                                                decoration: BoxDecoration(
                                                  color: BrandTokens.eventDot,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              event.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: BrandText.m.copyWith(
                                                color: BrandTokens.ink,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
                if (isSelected || isToday)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected
                                ? BrandTokens.brand
                                : BrandTokens.ink,
                            width: isSelected ? 2 : 1.5,
                          ),
                        ),
                      ),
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
