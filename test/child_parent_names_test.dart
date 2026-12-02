import 'package:coparentes/features/child/widgets/child_parent_names.dart';
import 'package:coparentes/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final createdAt = DateTime(2026, 1, 12);

  Workspace workspace({
    String? parentA,
    String? parentB,
  }) {
    return Workspace(
      id: 'ws',
      name: 'Demo',
      members: [
        if (parentA != null)
          AppUser(
            id: 'a',
            name: parentA,
            email: 'a@x',
            role: UserRole.parentA,
            createdAt: createdAt,
          ),
        if (parentB != null)
          AppUser(
            id: 'b',
            name: parentB,
            email: 'b@x',
            role: UserRole.parentB,
            createdAt: createdAt,
          ),
      ],
      children: const [],
      createdAt: createdAt,
    );
  }

  group('ChildParentNames', () {
    test('firstName uses workspace and falls back', () {
      final ws = workspace(parentA: 'Anna Kowalska', parentB: 'Marek Kowalski');
      expect(
        ChildParentNames.firstName(
          ws,
          UserRole.parentA,
          fallback: 'Mama',
        ),
        'Anna',
      );
      expect(
        ChildParentNames.firstName(
          null,
          UserRole.parentA,
          fallback: 'Mama',
        ),
        'Mama',
      );
      expect(
        ChildParentNames.firstName(
          workspace(),
          UserRole.parentB,
          fallback: 'Tata',
        ),
        'Tata',
      );
    });

    test('sleepAtLine prefers first name', () {
      final ws = workspace(parentA: 'Anna Kowalska', parentB: 'Marek');
      expect(
        ChildParentNames.sleepAtLine(ws, UserRole.parentA),
        'Dziś śpisz u Anna.',
      );
      expect(
        ChildParentNames.sleepAtLine(null, UserRole.parentB),
        'Dziś śpisz u taty.',
      );
      expect(
        ChildParentNames.sleepAtLine(ws, null),
        'Dziś bez ustalonej opieki.',
      );
    });

    test('greetingFirstName empty when missing', () {
      expect(ChildParentNames.greetingFirstName(null), '');
      expect(ChildParentNames.greetingFirstName(''), '');
      expect(ChildParentNames.greetingFirstName('  '), '');
      expect(ChildParentNames.greetingFirstName('Zosia Kowalska'), 'Zosia');
    });

    test('chatEyebrow and legend', () {
      final ws = workspace(parentA: 'Anna', parentB: 'Marek');
      expect(ChildParentNames.chatEyebrow(ws), 'ANNA I MAREK');
      expect(ChildParentNames.chatEyebrow(null), 'MAMA I TATA');
      expect(ChildParentNames.legendWith(ws, UserRole.parentA), 'u Anna');
    });
  });
}
