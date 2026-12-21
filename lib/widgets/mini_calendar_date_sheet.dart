import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_theme.dart';
import '../theme/brand_tokens.dart';
import 'booking_style_calendar_picker.dart';
import 'package:coparentes/l10n/app_strings.dart';

/// Result of a mini-calendar sheet (range or multi-select).
class MiniCalendarResult {
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final Set<String> selectedDates;

  const MiniCalendarResult({
    this.rangeStart,
    this.rangeEnd,
    this.selectedDates = const {},
  });
}

/// iOS / booking-style row: tap opens [showMiniCalendarSheet].
class IosDateFieldRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  final bool isDark;

  const IosDateFieldRow({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final labelColor = isDark ? Colors.white70 : AppTheme.textSecondary;
    final valueColor = isDark ? Colors.white : AppTheme.textPrimary;

    return Material(
      color: isDark ? const Color(0xFF1C1C1E) : BrandTokens.paper,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: BrandTokens.tap),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: valueColor,
                    ),
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.accentColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, size: 20, color: labelColor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a compact single-month calendar bottom sheet.
Future<MiniCalendarResult?> showMiniCalendarSheet({
  required BuildContext context,
  required BookingCalendarMode mode,
  required Color accentColor,
  String title = 'Wybierz daty',
  String? subtitle,
  DateTime? initialMonth,
  DateTime? rangeStart,
  DateTime? rangeEnd,
  Set<String> selectedDates = const {},
  Color? Function(DateTime day)? colorForDay,

  /// When true (default), range mode requires start and end before confirm.
  /// Set false for single-day pickers that only need one tap.
  bool requireCompleteRange = true,
}) {
  return showModalBottomSheet<MiniCalendarResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: BrandTokens.paper,
    constraints: const BoxConstraints(maxWidth: 420),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(BrandTokens.radius),
      ),
    ),
    builder: (context) {
      return _MiniCalendarSheet(
        mode: mode,
        accentColor: accentColor,
        title: title,
        subtitle: subtitle,
        initialMonth: initialMonth ?? rangeStart ?? DateTime.now(),
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
        selectedDates: selectedDates,
        colorForDay: colorForDay,
        requireCompleteRange: requireCompleteRange,
      );
    },
  );
}

/// Pure range-tap transition used by the mini calendar (and unit tests).
({DateTime? start, DateTime? end}) bookingApplyRangeTap({
  required DateTime? rangeStart,
  required DateTime? rangeEnd,
  required DateTime day,
}) {
  final normalized = bookingNormalizeDate(day);
  final start = rangeStart == null ? null : bookingNormalizeDate(rangeStart);
  final end = rangeEnd == null ? null : bookingNormalizeDate(rangeEnd);

  if (start == null || end != null) {
    return (start: normalized, end: null);
  }
  if (normalized.isBefore(start)) {
    return (start: normalized, end: start);
  }
  return (start: start, end: normalized);
}

class _MiniCalendarSheet extends StatefulWidget {
  final BookingCalendarMode mode;
  final Color accentColor;
  final String title;
  final String? subtitle;
  final DateTime initialMonth;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final Set<String> selectedDates;
  final Color? Function(DateTime day)? colorForDay;
  final bool requireCompleteRange;

  const _MiniCalendarSheet({
    required this.mode,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    required this.initialMonth,
    required this.rangeStart,
    required this.rangeEnd,
    required this.selectedDates,
    this.colorForDay,
    this.requireCompleteRange = true,
  });

  @override
  State<_MiniCalendarSheet> createState() => _MiniCalendarSheetState();
}

class _MiniCalendarSheetState extends State<_MiniCalendarSheet> {
  List<String> _weekdayLabels(BuildContext context) {
    if (Localizations.localeOf(context).languageCode == 'en') {
      return const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    }
    return const ['Pn', 'Wt', 'Śr', 'Cz', 'Pt', 'So', 'Nd'];
  }

  String get _dateLocale =>
      Localizations.localeOf(context).languageCode == 'en' ? 'en_GB' : 'pl_PL';
  late DateTime _month;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  late Set<String> _selectedDates;

  @override
  void initState() {
    super.initState();
    final seed = widget.initialMonth;
    _month = DateTime(seed.year, seed.month, 1);
    _rangeStart = widget.rangeStart == null
        ? null
        : bookingNormalizeDate(widget.rangeStart!);
    _rangeEnd =
        widget.rangeEnd == null ? null : bookingNormalizeDate(widget.rangeEnd!);
    _selectedDates = Set<String>.from(widget.selectedDates);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta, 1);
    });
  }

  void _handleDayTap(DateTime day) {
    if (widget.mode == BookingCalendarMode.range) {
      final next = bookingApplyRangeTap(
        rangeStart: _rangeStart,
        rangeEnd: _rangeEnd,
        day: day,
      );
      setState(() {
        _rangeStart = next.start;
        _rangeEnd = next.end;
      });
      return;
    }

    final normalized = bookingNormalizeDate(day);
    final key = bookingDateKey(normalized);
    setState(() {
      if (_selectedDates.contains(key)) {
        _selectedDates.remove(key);
      } else {
        _selectedDates.add(key);
      }
    });
  }

  bool _canConfirm() {
    if (widget.mode == BookingCalendarMode.range) {
      if (widget.requireCompleteRange) {
        return _rangeStart != null && _rangeEnd != null;
      }
      return _rangeStart != null;
    }
    return _selectedDates.isNotEmpty;
  }

  void _confirm() {
    if (!_canConfirm()) {
      return;
    }
    final start = _rangeStart;
    final end =
        widget.requireCompleteRange ? _rangeEnd : (_rangeEnd ?? _rangeStart);
    Navigator.pop(
      context,
      MiniCalendarResult(
        rangeStart: start,
        rangeEnd: end,
        selectedDates: Set<String>.from(_selectedDates),
      ),
    );
  }

  bool _isRangeStart(DateTime day) =>
      _rangeStart != null &&
      bookingNormalizeDate(day) == bookingNormalizeDate(_rangeStart!);

  bool _isRangeEnd(DateTime day) =>
      _rangeEnd != null &&
      bookingNormalizeDate(day) == bookingNormalizeDate(_rangeEnd!);

  bool _isInRange(DateTime day) {
    if (_rangeStart == null || _rangeEnd == null) {
      return false;
    }
    final normalized = bookingNormalizeDate(day);
    return !normalized.isBefore(_rangeStart!) &&
        !normalized.isAfter(_rangeEnd!);
  }

  bool _isSelected(DateTime day) {
    if (widget.mode == BookingCalendarMode.multiSelect) {
      return _selectedDates.contains(bookingDateKey(day));
    }
    return _isRangeStart(day) || _isRangeEnd(day);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final title =
        _capitalize(DateFormat('LLLL yyyy', _dateLocale).format(_month));

    final sheetWidth = MediaQuery.sizeOf(context).width;
    final hPad = sheetWidth >= 7 * BrandTokens.tap + 32
        ? 16.0
        : math.max(0.0, (sheetWidth - 7 * BrandTokens.tap) / 2);
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 12),
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              if (widget.subtitle != null) ...[
                SizedBox(height: 4),
                Text(
                  widget.subtitle!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
              SizedBox(height: 12),
              Row(
                children: [
                  IconButton(
                    constraints: const BoxConstraints(
                      minWidth: BrandTokens.tap,
                      minHeight: BrandTokens.tap,
                    ),
                    onPressed: () => _shiftMonth(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    constraints: const BoxConstraints(
                      minWidth: BrandTokens.tap,
                      minHeight: BrandTokens.tap,
                    ),
                    onPressed: () => _shiftMonth(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              Row(
                children: _weekdayLabels(context)
                    .map(
                      (label) => Expanded(
                        child: Center(
                          child: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              SizedBox(height: 4),
              ..._buildWeekRows(),
              SizedBox(height: 12),
              Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BrandTokens.buttonBorderRadius,
                      ),
                    ),
                    child: Text(context.tr('Anuluj')),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _canConfirm() ? _confirm : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: widget.accentColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          widget.accentColor.withValues(alpha: 0.35),
                      disabledForegroundColor: Colors.white70,
                      minimumSize: const Size(120, BrandTokens.tap),
                      shape: RoundedRectangleBorder(
                          borderRadius: BrandTokens.buttonBorderRadius),
                    ),
                    child: Text(context.tr('Zatwierdź')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildWeekRows() {
    final cells = _daysInMonthGrid(_month);
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 7) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: List.generate(7, (index) {
              final day = cells[i + index];
              return Expanded(child: _buildDayCell(day));
            }),
          ),
        ),
      );
    }
    return rows;
  }

  Widget _buildDayCell(DateTime? day) {
    if (day == null || day.month != _month.month) {
      return const SizedBox(height: BrandTokens.tap);
    }

    final selected = _isSelected(day);
    final inRange = widget.mode == BookingCalendarMode.range && _isInRange(day);
    final isEndpoint = _isRangeStart(day) || _isRangeEnd(day);
    final isToday =
        bookingNormalizeDate(day) == bookingNormalizeDate(DateTime.now());

    Color? background;
    Color textColor = AppTheme.textPrimary;
    BorderRadius radius = BorderRadius.circular(BrandTokens.radius);

    if (widget.mode == BookingCalendarMode.range && inRange && !isEndpoint) {
      background = widget.accentColor.withValues(alpha: 0.14);
      radius = BorderRadius.zero;
    }

    if (selected || isEndpoint) {
      background = widget.colorForDay?.call(day) ?? widget.accentColor;
      textColor = BrandTokens.creamLight;
      radius = BorderRadius.circular(BrandTokens.radius);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _handleDayTap(day),
        borderRadius: BorderRadius.circular(BrandTokens.radius),
        child: Container(
          height: BrandTokens.tap,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            color: background,
            borderRadius: radius,
            border: isToday && !selected
                ? Border.all(color: BrandTokens.olive, width: 1.5)
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  List<DateTime?> _daysInMonthGrid(DateTime month) {
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday - 1;
    final cells = <DateTime?>[];

    for (var i = 0; i < leading; i++) {
      cells.add(null);
    }
    for (var day = 1; day <= daysInMonth; day++) {
      cells.add(DateTime(month.year, month.month, day));
    }
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return cells;
  }

  String _capitalize(String value) {
    if (value.isEmpty) {
      return value;
    }
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }
}
