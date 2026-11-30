import 'package:intl/intl.dart';

import '../../../models/models.dart';
import '../../../utils/calendar_date_utils.dart';

/// Pure hint strings for child hub stones (Stage 7). Unit-testable.
abstract final class ChildStoneHints {
  static String planAffairs(int eventCount) {
    if (eventCount <= 0) return 'brak spraw';
    if (eventCount == 1) return '1 sprawa';
    if (eventCount >= 2 && eventCount <= 4) return '$eventCount sprawy';
    return '$eventCount spraw';
  }

  /// Next upcoming event after [now], else empty.
  static String calendarNext(
    List<CalendarEvent> events,
    DateTime now, {
    String locale = 'pl',
  }) {
    final upcoming = events.where((e) {
      final start = e.startDate;
      return !start.isBefore(DateTime(now.year, now.month, now.day));
    }).toList()
      ..sort((a, b) => compareEventTimes(a.startDate, b.startDate));

    if (upcoming.isEmpty) return '';

    final next = upcoming.first;
    final day = DateTime(
      next.startDate.year,
      next.startDate.month,
      next.startDate.day,
    );
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    String when;
    if (day == today) {
      when = 'dziś';
    } else if (day == tomorrow) {
      when = 'jutro';
    } else {
      when = DateFormat('EEEE', locale).format(next.startDate).toLowerCase();
    }

    final title = next.title.trim();
    if (title.isEmpty) return when;
    return '$title $when'.trim();
  }

  static String chatUnread(int unreadMessages) {
    if (unreadMessages <= 0) return '';
    if (unreadMessages == 1) return '1 nowa';
    return '$unreadMessages nowe';
  }

  static String listOpenItems(int uncheckedCount) {
    if (uncheckedCount <= 0) return '';
    if (uncheckedCount == 1) return '1 pozycja';
    if (uncheckedCount >= 2 && uncheckedCount <= 4) {
      return '$uncheckedCount pozycje';
    }
    return '$uncheckedCount pozycji';
  }

  static String sleepAtParent(UserRole? custodian) {
    if (custodian == UserRole.parentA) return 'Dziś śpisz u mamy.';
    if (custodian == UserRole.parentB) return 'Dziś śpisz u taty.';
    return 'Dziś bez ustalonej opieki.';
  }
}
