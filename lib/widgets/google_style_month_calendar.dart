import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../l10n/locale_policy.dart';
import '../models/models.dart';
import '../theme/brand_text.dart';
import '../theme/brand_tokens.dart';
import '../utils/calendar_date_utils.dart';
import '../utils/demo_time.dart';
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
  final VoidCallback onTodayPressed;

  const GoogleStyleMonthCalendar({
    super.key,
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
    required this.onTodayPressed,
  });

  @override
  State<GoogleStyleMonthCalendar> createState() => _GoogleStyleMonthCalendarState();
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
    return Column(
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
          onTodayPressed: widget.onTodayPressed,
        ),
        Expanded(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: BrandTokens.paper,
              border: Border(
                top: BrandTokens.hairline,
                bottom: BrandTokens.hairline,
              ),
            ),
            child: PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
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
          ),
        ),
      ],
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
        const daysOfWeekHeight = 30.0;
        final availableHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 600.0;
        final rowHeight =
            ((availableHeight - daysOfWeekHeight) / 6).clamp(48.0, 96.0);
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

        return TableCalendar<void>(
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
      calendarStyle: CalendarStyle(
        cellMargin: EdgeInsets.zero,
        cellPadding: EdgeInsets.zero,
        tablePadding: EdgeInsets.zero,
        tableBorder: TableBorder(
          horizontalInside: BorderSide(
            color: BrandTokens.lineColor,
            width: BrandTokens.lineWidth,
          ),
          verticalInside: BorderSide(
            color: BrandTokens.lineColor,
            width: BrandTokens.lineWidth,
          ),
        ),
        outsideDaysVisible: true,
      ),
      daysOfWeekStyle: DaysOfWeekStyle(
        weekdayStyle: BrandText.small.copyWith(
          fontWeight: FontWeight.w600,
          color: BrandTokens.muted,
        ),
        weekendStyle: BrandText.small.copyWith(
          fontWeight: FontWeight.w600,
          color: BrandTokens.muted,
        ),
      ),
    );
      },
    );
  }
}

class _MonthHeader extends StatelessWidget {
  final DateTime focusedDay;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onTodayPressed;

  const _MonthHeader({
    required this.focusedDay,
    required this.onPrevious,
    required this.onNext,
    required this.onTodayPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: BrandTokens.paper,
      padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_up),
            tooltip: context.tr('Poprzedni miesiąc'),
            onPressed: onPrevious,
            color: BrandTokens.olive,
          ),
          Expanded(
            child: Text(
              _formatMonthYear(context, focusedDay),
              textAlign: TextAlign.center,
              style: BrandText.bodyStrong.copyWith(color: BrandTokens.ink),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down),
            tooltip: context.tr('Następny miesiąc'),
            onPressed: onNext,
            color: BrandTokens.olive,
          ),
          TextButton(
            onPressed: onTodayPressed,
            style: TextButton.styleFrom(
              foregroundColor: BrandTokens.action,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: const Size(BrandTokens.tap, BrandTokens.tap),
            ),
            child: Text(
              context.tr('Dziś'),
              style: BrandText.button.copyWith(color: BrandTokens.action),
            ),
          ),
        ],
      ),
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
        if (sortedEvents.isNotEmpty)
          _eventCountTagLabel(sortedEvents.length),
      ].join(', '),
      child: GestureDetector(
        onTap: _handleDayTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _cellBackground(),
              borderRadius: BorderRadius.circular(BrandTokens.radius),
              border: isSelected || isToday
                  ? Border.all(color: BrandTokens.brand, width: 2)
                  : Border.all(color: BrandTokens.lineColor, width: 1),
            ),
            child: Opacity(
              opacity: isOutside ? 0.45 : 1,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(3, 3, 3, 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isException)
                              Padding(
                                padding: const EdgeInsets.only(right: 2, top: 1),
                                child: Icon(
                                  Icons.star,
                                  size: 10,
                                  color: isOutside
                                      ? BrandTokens.muted
                                      : BrandTokens.warn,
                                ),
                              ),
                            if (hasPending)
                              Padding(
                                padding: const EdgeInsets.only(right: 2, top: 1),
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  color: isOutside
                                      ? BrandTokens.muted
                                      : BrandTokens.warn,
                                ),
                              ),
                            _DayNumber(
                              day: day.day,
                              isToday: isToday,
                              isOutside: isOutside,
                            ),
                          ],
                        ),
                      ),
                    ),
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
                                (event) => _EventChip(
                                  event: event,
                                  onDoubleTap: onEventDoubleTap == null
                                      ? null
                                      : () => onEventDoubleTap!(event),
                                ),
                              ),
                              if (hiddenCount > 0)
                                Padding(
                                  padding: const EdgeInsets.only(left: 2, top: 1),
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
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _cellBackground() {
    if (slots.isEmpty) {
      return BrandTokens.paper;
    }
    final isParentA = slots.first.custodian == UserRole.parentA;
    return isParentA ? BrandTokens.parentASoft : BrandTokens.parentBSoft;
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
    final textColor = isOutside ? BrandTokens.muted : BrandTokens.ink;

    Widget child = Text(
      '$day',
      style: BrandText.small.copyWith(
        fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
        color: textColor,
      ),
    );

    if (isToday) {
      child = Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: BrandTokens.brand, width: 2),
          borderRadius: BorderRadius.circular(BrandTokens.radius),
        ),
        child: child,
      );
    }

    return child;
  }
}

class _EventTag extends StatelessWidget {
  final String label;

  const _EventTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      color: BrandTokens.paper,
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
  final VoidCallback? onDoubleTap;

  const _EventChip({
    required this.event,
    this.onDoubleTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: onDoubleTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        color: BrandTokens.paper,
        child: Text(
          _label(event),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: BrandText.tag.copyWith(color: BrandTokens.ink),
        ),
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
