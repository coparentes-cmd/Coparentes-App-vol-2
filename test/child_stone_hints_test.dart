import 'package:coparentes/features/child/widgets/child_stone_hints.dart';
import 'package:coparentes/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChildStoneHints', () {
    test('planAffairs pluralization', () {
      expect(ChildStoneHints.planAffairs(0), 'brak spraw');
      expect(ChildStoneHints.planAffairs(1), '1 sprawa');
      expect(ChildStoneHints.planAffairs(3), '3 sprawy');
      expect(ChildStoneHints.planAffairs(5), '5 spraw');
    });

    test('chatUnread', () {
      expect(ChildStoneHints.chatUnread(0), '');
      expect(ChildStoneHints.chatUnread(1), '1 nowa');
      expect(ChildStoneHints.chatUnread(2), '2 nowe');
    });

    test('sleepAtParent', () {
      expect(
        ChildStoneHints.sleepAtParent(UserRole.parentA),
        'Dziś śpisz u mamy.',
      );
      expect(
        ChildStoneHints.sleepAtParent(UserRole.parentB),
        'Dziś śpisz u taty.',
      );
      expect(
        ChildStoneHints.sleepAtParent(null),
        'Dziś bez ustalonej opieki.',
      );
    });
  });
}
