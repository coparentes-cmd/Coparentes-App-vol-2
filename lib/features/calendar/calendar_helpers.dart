import '../../../data/api/app_api_client.dart';
import '../../../models/models.dart';
import '../../../utils/custody_schedule_utils.dart';

String formatSwapDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}.'
      '${date.month.toString().padLeft(2, '0')}.'
      '${date.year}';
}

/// Counts in-month custody days for the legend (presentation only).
({int parentA, int parentB}) countCustodyDaysInMonth({
  required DateTime focusedMonth,
  required List<CustodySlot> Function(DateTime day) getSlotsForDay,
}) {
  final year = focusedMonth.year;
  final month = focusedMonth.month;
  final daysInMonth = DateTime(year, month + 1, 0).day;
  var parentA = 0;
  var parentB = 0;
  for (var day = 1; day <= daysInMonth; day++) {
    final date = DateTime(year, month, day);
    final slots = getSlotsForDay(date);
    if (slots.isEmpty) {
      continue;
    }
    switch (slots.first.custodian) {
      case UserRole.parentA:
        parentA++;
      case UserRole.parentB:
        parentB++;
      case UserRole.child:
      case UserRole.observer:
        break;
    }
  }
  return (parentA: parentA, parentB: parentB);
}

/// Monday-start week containing [day] (local calendar dates).
List<DateTime> weekDaysContaining(DateTime day) {
  final monday = mondayOfCalendarWeek(
    DateTime(day.year, day.month, day.day),
  );
  return List<DateTime>.generate(
    7,
    (i) => DateTime(monday.year, monday.month, monday.day + i),
  );
}

String weekdayShortLabel(DateTime day) {
  const labels = ['Pn', 'Wt', 'Śr', 'Cz', 'Pt', 'So', 'Nd'];
  return labels[day.weekday - 1];
}

const _monthShortPl = [
  'sty',
  'lut',
  'mar',
  'kwi',
  'maj',
  'cze',
  'lip',
  'sie',
  'wrz',
  'paź',
  'lis',
  'gru',
];

/// e.g. "23 lis – 29 lis 2026" for the week header (mockup).
String weekRangeLabel(List<DateTime> days) {
  if (days.isEmpty) {
    return '';
  }
  final start = days.first;
  final end = days.last;
  final startLabel = '${start.day} ${_monthShortPl[start.month - 1]}';
  final endLabel =
      '${end.day} ${_monthShortPl[end.month - 1]} ${end.year}';
  return '$startLabel – $endLabel';
}

String eventCountTagLabel(int count) {
  if (count <= 0) {
    return '';
  }
  if (count == 1) {
    return '1 termin';
  }
  return '$count terminy';
}

String formatScheduleRange(CustodySchedule schedule) {
  final start =
      '${schedule.startDate.day}.${schedule.startDate.month}.${schedule.startDate.year}';
  final end = schedule.endDate;
  if (end == null) {
    return start;
  }
  return '$start – ${end.day}.${end.month}.${end.year}';
}

String calendarActionError(Object error, String actionLabel) {
  if (error is StateError && error.message == 'schedule_locked') {
    return 'Grafik jest zablokowany. Zmiany wymagają akceptacji drugiego rodzica.';
  }
  if (error is ApiException) {
    if (error.message == 'invalid_request') {
      return 'Nieprawidłowe dane $actionLabel. Sprawdź wybrane daty.';
    }
    if (error.message == 'swap_not_allowed') {
      return 'Nie możesz odpowiedzieć na własny wniosek o zamianę.';
    }
    if (error.message == 'schedule_not_active') {
      return 'Zmiany dni są możliwe dopiero po zaakceptowaniu grafiku opieki.';
    }
    if (error.message == 'schedule_locked') {
      return 'Grafik jest zablokowany. Zmiany wymagają akceptacji drugiego rodzica.';
    }
    if (error.message == 'schedule_not_allowed' ||
        error.message == 'exception_not_allowed') {
      return 'Nie możesz odpowiedzieć na własną prośbę.';
    }
    if (error.statusCode >= 500) {
      return 'Błąd serwera. Spróbuj ponownie za chwilę.';
    }
  }
  return 'Nie udało się wysłać $actionLabel.';
}
