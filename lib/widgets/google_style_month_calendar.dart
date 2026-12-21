import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../l10n/locale_policy.dart';
import '../models/models.dart';
import '../theme/brand_text.dart';
import '../theme/brand_tokens.dart';
import '../utils/calendar_date_utils.dart';
import '../utils/demo_time.dart';
import 'brand_button.dart';
import 'package:coparentes/l10n/app_strings.dart';

String _eventCountTagLabel(int count) {
  if (count <= 0) {
    return '';
  }
  if (count == 1) {
    return '1 termin';
  }
  return '$count terminy';
}

const _maxVisibleEventsDesktop = 3;

int _maxVisibleEventsForRowHeight(double rowHeight) {
  if (rowHeight >= 90) {
    return _maxVisibleEventsDesktop;
  }
  if (rowHeight >= 76) {
    return 2;
  }
  if (rowHeight >= 62) {
    return 1;
  }
  return 0;
}

DateTime _monthStart(DateTime date) => DateTime(date.year, date.month, 1);

int _monthIndex(DateTime from, DateTime to) {
  return (to.year - from.year) * 12 + (to.month - from.month);
}

DateTime _monthByIndex(DateTime firstMonth, int index) {
  return DateTime(firstMonth.year, firstMonth.month + index, 1);
}

/// Month grid styled like Google Calendar — day cells show event chips inline.
class GoogleStyleMonthCalendar extends StatefulWidget {
  final DateTime focusedDay;
  final DateTime selectedDay;
  final Color accentColor;
  final List<CustodySlot> Function(DateTime day) getSlotsForDay;
  final List<CalendarEvent> Function(DateTime day) getEventsForDay;
  final bool Function(DateTime day)? isExceptionDay;
  final bool Function(DateTime day)? hasPendingException;
  final ValueChanged<DateTime> onDaySelected;
  final ValueChanged<DateTime>? onDayTap;
  final ValueChanged<CalendarEvent>? onEventDoubleTap;
  final ValueChanged<DateTime> onMonthChanged;

  /// Null = ukryj przycisk „Dziś” (v7 — wybór dnia w siatce).
  final VoidCallback? onTodayPressed;

  /// Opcjonalna legenda (Mama/Tata) w rzędzie z przyciskiem „Dziś”.
  final Widget? legend;

  const GoogleStyleMonthCalendar({
    super.key,
    this.legend,
    required this.focusedDay,
    required this.selectedDay,
    required this.accentColor,
    required this.getSlotsForDay,
    required this.getEventsForDay,
    this.isExceptionDay,
    this.hasPendingException,
    required this.onDaySelected,
    this.onDayTap,
    this.onEventDoubleTap,
    required this.onMonthChanged,
    this.onTodayPressed,
  });

  @override
  State<GoogleStyleMonthCalendar> createState() =>
      _GoogleStyleMonthCalendarState();
}

class _GoogleStyleMonthCalendarState extends State<GoogleStyleMonthCalendar> {
  late final DateTime _firstMonth;
  late final DateTime _lastMonth;
  late final int _monthCount;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _firstMonth = _monthStart(
      DateTime.now().subtract(const Duration(days: 365)),
    );
    _lastMonth = _monthStart(
      DateTime.now().add(const Duration(days: 730)),
    );
    _monthCount = _monthIndex(_firstMonth, _lastMonth) + 1;
    _pageController = PageController(
      initialPage: _monthIndex(_firstMonth, _monthStart(widget.focusedDay)),
    );
  }

  @override
  void didUpdateWidget(GoogleStyleMonthCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldMonth = _monthStart(oldWidget.focusedDay);
    final newMonth = _monthStart(widget.focusedDay);
    if (oldMonth == newMonth || !_pageController.hasClients) {
      return;
    }

    final targetPage = _monthIndex(_firstMonth, newMonth);
    final currentPage = _pageController.page?.round();
    if (currentPage != targetPage) {
      _pageController.jumpToPage(targetPage);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onVerticalPageChanged(int index) {
    final month = _monthByIndex(_firstMonth, index);
    final focusedMonth = _monthStart(widget.focusedDay);
    if (focusedMonth.year != month.year || focusedMonth.month != month.month) {
      widget.onMonthChanged(month);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Month grid cannot host textScale 2.0 — cap the whole calendar chrome.
    final rawScale = MediaQuery.textScalerOf(context).scale(1);
    final cappedScale = rawScale.clamp(1.0, 1.25);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(cappedScale),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MonthHeader(
            focusedDay: widget.focusedDay,
            onPrevious: () => widget.onMonthChanged(
              DateTime(widget.focusedDay.year, widget.focusedDay.month - 1, 1),
            ),
            onNext: () => widget.onMonthChanged(
              DateTime(widget.focusedDay.year, widget.focusedDay.month + 1, 1),
            ),
          ),
          CalendarLegendTodayRow(
            legend: widget.legend,
            onTodayPressed: widget.onTodayPressed,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxPad = BrandTokens.gutter - 1.5;
                final needed = 7 * BrandTokens.tap;
                final pad = constraints.maxWidth >= needed
                    ? math.min(maxPad, (constraints.maxWidth - needed) / 2)
                    : 0.0;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: pad),
                  child: PageView.builder(
                    controller: _pageController,
                    // Parent ListView owns vertical scroll; month changes via arrows.
                    physics: const NeverScrollableScrollPhysics(),
                    scrollDirection: Axis.horizontal,
                    onPageChanged: _onVerticalPageChanged,
                    itemCount: _monthCount,
                    itemBuilder: (context, index) {
                      final month = _monthByIndex(_firstMonth, index);
                      return _MonthGrid(
                        month: month,
                        selectedDay: widget.selectedDay,
                        accentColor: widget.accentColor,
                        getSlotsForDay: widget.getSlotsForDay,
                        getEventsForDay: widget.getEventsForDay,
                        isExceptionDay: widget.isExceptionDay,
                        hasPendingException: widget.hasPendingException,
                        onDaySelected: widget.onDaySelected,
                        onDayTap: widget.onDayTap,
                        onEventDoubleTap: widget.onEventDoubleTap,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  final DateTime month;
  final DateTime selectedDay;
  final Color accentColor;
  final List<CustodySlot> Function(DateTime day) getSlotsForDay;
  final List<CalendarEvent> Function(DateTime day) getEventsForDay;
  final bool Function(DateTime day)? isExceptionDay;
  final bool Function(DateTime day)? hasPendingException;
  final ValueChanged<DateTime> onDaySelected;
  final ValueChanged<DateTime>? onDayTap;
  final ValueChanged<CalendarEvent>? onEventDoubleTap;

  const _MonthGrid({
    required this.month,
    required this.selectedDay,
    required this.accentColor,
    required this.getSlotsForDay,
    required this.getEventsForDay,
    this.isExceptionDay,
    this.hasPendingException,
    required this.onDaySelected,
    this.onDayTap,
    this.onEventDoubleTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final daysOfWeekHeight = (30.0 * textScale).clamp(30.0, 56.0);
        final availableHeight =
            constraints.maxHeight.isFinite ? constraints.maxHeight : 600.0;
        // Never force a min taller than the parent — that caused
        // "BOTTOM OVERFLOWED BY … PIXELS" when the selected-day card
        // left the month grid with less vertical space.
        final minGridHeight = daysOfWeekHeight + 6 * BrandTokens.tap;
        final gridHeight = math.max(availableHeight, minGridHeight);
        final rawRow = (gridHeight - daysOfWeekHeight) / 6;
        final rowHeight = rawRow.isFinite && rawRow > 0
            ? rawRow.clamp(BrandTokens.tap, 96.0)
            : BrandTokens.tap;
        final maxVisibleEvents = _maxVisibleEventsForRowHeight(rowHeight);

        Widget dayCell({
          required DateTime day,
          required bool isSelected,
          required bool isOutside,
        }) {
          return _DayCell(
            day: day,
            isToday: isSameDay(day, DemoTime.now()),
            isSelected: isSelected,
            isOutside: isOutside,
            slots: getSlotsForDay(day),
            events: getEventsForDay(day),
            accentColor: accentColor,
            onDaySelected: onDaySelected,
            onDayTap: onDayTap,
            onEventDoubleTap: onEventDoubleTap,
            isException: isExceptionDay?.call(day) ?? false,
            hasPending: hasPendingException?.call(day) ?? false,
            maxVisibleEvents: maxVisibleEvents,
          );
        }

        final calendar = TableCalendar<void>(
          firstDay: DateTime.now().subtract(const Duration(days: 365)),
          lastDay: DateTime.now().add(const Duration(days: 730)),
          focusedDay: month,
          selectedDayPredicate: (day) => isSameDay(day, selectedDay),
          locale: Localizations.localeOf(context).languageCode == 'en'
              ? 'en_GB'
              : 'pl_PL',
          startingDayOfWeek: StartingDayOfWeek.monday,
          availableGestures: AvailableGestures.none,
          pageAnimationEnabled: false,
          sixWeekMonthsEnforced: true,
          daysOfWeekHeight: daysOfWeekHeight,
          rowHeight: rowHeight,
          onDaySelected: (selected, focused) => onDaySelected(selected),
          headerVisible: false,
          calendarBuilders: CalendarBuilders<void>(
            defaultBuilder: (context, day, focused) => dayCell(
              day: day,
              isSelected: isSameDay(day, selectedDay),
              isOutside: day.month != month.month,
            ),
            todayBuilder: (context, day, focused) => dayCell(
              day: day,
              isSelected: isSameDay(day, selectedDay),
              isOutside: day.month != month.month,
            ),
            selectedBuilder: (context, day, focused) => dayCell(
              day: day,
              isSelected: true,
              isOutside: day.month != month.month,
            ),
            outsideBuilder: (context, day, focused) => dayCell(
              day: day,
              isSelected: isSameDay(day, selectedDay),
              isOutside: true,
            ),
          ),
          calendarStyle: const CalendarStyle(
            // Linie siatki rysuje border komórki (ink) — bez dodatkowego gapu.
            cellMargin: EdgeInsets.zero,
            cellPadding: EdgeInsets.zero,
            tablePadding: EdgeInsets.zero,
            outsideDaysVisible: true,
          ),
          daysOfWeekStyle: DaysOfWeekStyle(
            weekdayStyle: BrandText.small.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: BrandTokens.muted,
            ),
            weekendStyle: BrandText.small.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: BrandTokens.muted,
            ),
          ),
        );
        if (availableHeight + 0.5 < minGridHeight) {
          return SingleChildScrollView(
            child: SizedBox(height: minGridHeight, child: calendar),
          );
        }
        return calendar;
      },
    );
  }
}

class _MonthHeader extends StatelessWidget {
  final DateTime focusedDay;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _MonthHeader({
    required this.focusedDay,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return CalendarPeriodNavRow(
      fontSize: 24,
      label: _formatMonthYear(context, focusedDay),
      previousTooltip: context.tr('Poprzedni miesiąc'),
      nextTooltip: context.tr('Następny miesiąc'),
      onPrevious: onPrevious,
      onNext: onNext,
    );
  }

  String _formatMonthYear(BuildContext context, DateTime date) {
    final locale = dateFormattingLocale(Localizations.localeOf(context));
    final raw = DateFormat('LLLL yyyy', locale).format(date);
    if (raw.isEmpty) {
      return raw;
    }
    return '${raw[0].toUpperCase()}${raw.substring(1)}';
  }
}

class _DayCell extends StatelessWidget {
  final DateTime day;
  final bool isToday;
  final bool isSelected;
  final bool isOutside;
  final List<CustodySlot> slots;
  final List<CalendarEvent> events;
  final Color accentColor;
  final ValueChanged<DateTime> onDaySelected;
  final ValueChanged<DateTime>? onDayTap;
  final ValueChanged<CalendarEvent>? onEventDoubleTap;
  final bool isException;
  final bool hasPending;
  final int maxVisibleEvents;

  const _DayCell({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.isOutside,
    required this.slots,
    required this.events,
    required this.accentColor,
    required this.onDaySelected,
    this.onDayTap,
    this.onEventDoubleTap,
    this.isException = false,
    this.hasPending = false,
    this.maxVisibleEvents = _maxVisibleEventsDesktop,
  });

  void _handleDayTap() {
    onDaySelected(day);
    onDayTap?.call(day);
  }

  @override
  Widget build(BuildContext context) {
    final sortedEvents = List<CalendarEvent>.from(events)
      ..sort((a, b) => compareEventTimes(a.startDate, b.startDate));
    final visibleEvents = sortedEvents.take(maxVisibleEvents).toList();
    final hiddenCount = sortedEvents.length - visibleEvents.length;
    final tagLabel = maxVisibleEvents == 0 && sortedEvents.isNotEmpty
        ? _eventCountTagLabel(sortedEvents.length)
        : null;

    return Semantics(
      button: true,
      selected: isSelected,
      label: [
        '${day.day}',
        if (isToday) context.tr('Dziś'),
        if (slots.isNotEmpty)
          slots.first.custodian == UserRole.parentA
              ? context.tr('U Mamy')
              : context.tr('U Taty'),
        if (sortedEvents.isNotEmpty) _eventCountTagLabel(sortedEvents.length),
      ].join(', '),
      child: GestureDetector(
        onTap: _handleDayTap,
        onDoubleTap: onEventDoubleTap == null || sortedEvents.isEmpty
            ? null
            : () => onEventDoubleTap!(sortedEvents.first),
        behavior: HitTestBehavior.opaque,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            // Stała siatka 0.5 — bez zmiany rozmiaru przy zaznaczeniu.
            DecoratedBox(
              decoration: BoxDecoration(
                color: _cellBackground(),
                border: const Border(
                  right: BorderSide(
                    color: BrandTokens.ink,
                    width: 0.5,
                  ),
                  bottom: BorderSide(
                    color: BrandTokens.ink,
                    width: 0.5,
                  ),
                ),
              ),
              child: LayoutBuilder(
                builder: (context, cellConstraints) {
                  final compact = cellConstraints.maxHeight < 32;
                  final showEventDot =
                      sortedEvents.isNotEmpty && maxVisibleEvents == 0;
                  final dayHeader = Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _DayNumber(
                        day: day.day,
                        isToday: isToday,
                        isOutside: isOutside,
                      ),
                      if (showEventDot)
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: ExcludeSemantics(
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
                        ),
                      if (isException)
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.star,
                            size: 10,
                            color: isOutside
                                ? BrandTokens.muted
                                : BrandTokens.warn,
                          ),
                        ),
                    ],
                  );
                  if (compact) {
                    return Center(child: dayHeader);
                  }
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(2, 4, 2, 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        dayHeader,
                        if (maxVisibleEvents > 0)
                          Expanded(
                            child: ClipRect(
                              child: ListView(
                                padding: EdgeInsets.zero,
                                physics: const NeverScrollableScrollPhysics(),
                                children: [
                                  if (tagLabel != null)
                                    _EventTag(label: tagLabel)
                                  else ...[
                                    ...visibleEvents.map(
                                      (event) => _EventChip(event: event),
                                    ),
                                    if (hiddenCount > 0)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 2,
                                          top: 1,
                                        ),
                                        child: Text(
                                          '+$hiddenCount',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: BrandText.tag.copyWith(
                                            color: isOutside
                                                ? BrandTokens.muted
                                                : BrandTokens.ink,
                                          ),
                                        ),
                                      ),
                                  ],
                                ],
                              ),
                            ),
                          )
                        else if (sortedEvents.isNotEmpty)
                          const Spacer(),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Ramka zaznaczenia / dziś — overlay, zero wpływu na layout siatki.
            if (isSelected || isToday)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected ? BrandTokens.brand : BrandTokens.ink,
                        width: isSelected ? 2 : 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            if (hasPending)
              Positioned(
                top: 2,
                right: 2,
                child: ExcludeSemantics(
                  child: SizedBox(
                    width: 8,
                    height: 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: BrandTokens.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _cellBackground() {
    if (isOutside || slots.isEmpty) {
      return BrandTokens.bg;
    }
    final isParentA = slots.first.custodian == UserRole.parentA;
    return isParentA ? BrandTokens.calendarFillA : BrandTokens.calendarFillB;
  }
}

class _DayNumber extends StatelessWidget {
  final int day;
  final bool isToday;
  final bool isOutside;

  const _DayNumber({
    required this.day,
    required this.isToday,
    required this.isOutside,
  });

  @override
  Widget build(BuildContext context) {
    // v7: dziś = pogrubiona cyfra w teal; poza miesiącem = muted.
    final textColor = isOutside
        ? BrandTokens.muted
        : (isToday ? BrandTokens.brand : BrandTokens.ink);

    final style = BrandText.small.copyWith(
      fontSize: 13,
      fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
      color: textColor,
    );
    return Text('$day', style: style);
  }
}

BoxDecoration _eventChipDecoration({Color fill = BrandTokens.paper}) {
  return BoxDecoration(
    color: fill,
    borderRadius: BorderRadius.circular(BrandTokens.radiusTile),
    border: Border.all(
      color: BrandTokens.ink,
      width: BrandTokens.hairlineWidth,
    ),
  );
}

class _EventTag extends StatelessWidget {
  final String label;

  const _EventTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: _eventChipDecoration(),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: BrandText.tag.copyWith(color: BrandTokens.ink),
      ),
    );
  }
}

class _EventChip extends StatelessWidget {
  final CalendarEvent event;

  const _EventChip({
    required this.event,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: _eventChipDecoration(),
      child: Text(
        _label(event),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: BrandText.tag.copyWith(color: BrandTokens.ink),
      ),
    );
  }

  String _label(CalendarEvent event) {
    final timePrefix = formatEventTimeLabel(event.startDate);
    if (timePrefix == null) {
      return event.title;
    }
    return '$timePrefix ${event.title}';
  }
}

/// Rząd nawigacji okresu: „‹  Grudzień 2026  ›” (Newsreader 26 w400).
class CalendarPeriodNavRow extends StatelessWidget {
  final String label;
  final String previousTooltip;
  final String nextTooltip;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  /// Rozmiar tytułu (Newsreader); 26 w Kalendarzu, mniej dla dłuższych etykiet.
  final double fontSize;

  const CalendarPeriodNavRow({
    super.key,
    this.fontSize = 26,
    required this.label,
    required this.previousTooltip,
    required this.nextTooltip,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        BrandTokens.space8,
        BrandTokens.space4,
        BrandTokens.space8,
        0,
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            tooltip: previousTooltip,
            onPressed: onPrevious,
            color: BrandTokens.ink,
          ),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BrandText.hero.copyWith(
                color: BrandTokens.ink,
                fontSize: fontSize,
                fontWeight: FontWeight.w400,
                fontVariations: [
                  FontVariation('opsz', fontSize),
                  const FontVariation('wght', 400),
                ],
                height: 1.15,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            tooltip: nextTooltip,
            onPressed: onNext,
            color: BrandTokens.ink,
          ),
        ],
      ),
    );
  }
}

/// Rząd legendy (lewo) i przycisku „Dziś” z obrysem (prawo).
class CalendarLegendTodayRow extends StatelessWidget {
  final Widget? legend;
  final VoidCallback? onTodayPressed;

  const CalendarLegendTodayRow({
    super.key,
    this.legend,
    this.onTodayPressed,
  });

  @override
  Widget build(BuildContext context) {
    final today = onTodayPressed;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        BrandTokens.gutter,
        BrandTokens.space4,
        BrandTokens.gutter,
        BrandTokens.space8,
      ),
      child: Row(
        children: [
          Expanded(child: legend ?? const SizedBox.shrink()),
          if (today != null)
            TextButton(
              onPressed: today,
              style: BrandButtonStyles.surface(
                context,
                background: BrandTokens.bg,
                foreground: BrandTokens.ink,
                side: const BorderSide(
                  color: BrandTokens.ink,
                  width: BrandTokens.lineWidth,
                ),
                variant: BrandButtonVariant.secondary,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(BrandTokens.tap, BrandTokens.tap),
              ),
              child: Text(
                context.tr('Dziś'),
                style: BrandText.small.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: BrandTokens.ink,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
