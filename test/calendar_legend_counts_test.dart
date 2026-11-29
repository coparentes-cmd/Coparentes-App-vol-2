import 'package:coparentes/features/calendar/calendar_helpers.dart';
import 'package:coparentes/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CustodySlot slot(DateTime day, UserRole role) => CustodySlot(
        id: 's-${day.toIso8601String()}',
        date: day,
        custodian: role,
        source: CustodySlotSource.schedule,
      );

  test('countCustodyDaysInMonth tallies A/B for in-month days only', () {
    final counts = countCustodyDaysInMonth(
      focusedMonth: DateTime(2026, 8, 1),
      getSlotsForDay: (day) {
        if (day.month != 8) {
          return const [];
        }
        if (day.day <= 10) {
          return [slot(day, UserRole.parentA)];
        }
        if (day.day <= 20) {
          return [slot(day, UserRole.parentB)];
        }
        return const [];
      },
    );
    expect(counts.parentA, 10);
    expect(counts.parentB, 10);
  });

  test('weekDaysContaining starts on Monday and has 7 days', () {
    final week = weekDaysContaining(DateTime(2026, 8, 12)); // Wednesday
    expect(week, hasLength(7));
    expect(week.first, DateTime(2026, 8, 10));
    expect(week.last, DateTime(2026, 8, 16));
    expect(week.first.weekday, DateTime.monday);
  });

  test('eventCountTagLabel plurals', () {
    expect(eventCountTagLabel(0), '');
    expect(eventCountTagLabel(1), '1 termin');
    expect(eventCountTagLabel(3), '3 terminy');
  });
}
