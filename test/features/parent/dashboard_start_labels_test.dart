import 'package:coparentes/features/parent/widgets/dashboard_start_labels.dart';
import 'package:coparentes/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('dashboardChildSubject', () {
    test('empty → empty', () {
      expect(dashboardChildSubject(const []), '');
    });

    test('one child → first name', () {
      expect(
        dashboardChildSubject([
          ChildProfile(
            id: 'c1',
            name: 'Zosia Kowalska',
            dateOfBirth: DateTime(2016, 4, 18),
          ),
        ]),
        'Zosia',
      );
    });

    test('many children → dzieci / children', () {
      final kids = [
        ChildProfile(
          id: 'c1',
          name: 'Zosia Kowalska',
          dateOfBirth: DateTime(2016, 4, 18),
        ),
        ChildProfile(
          id: 'c2',
          name: 'Tomek Kowalski',
          dateOfBirth: DateTime(2013, 9, 7),
        ),
      ];
      expect(dashboardChildSubject(kids), 'dzieci');
      expect(dashboardChildSubject(kids, languageCode: 'en'), 'children');
    });
  });

  group('dashboardCustodyHeading', () {
    final handover = CustodySlot(
      id: 'h1',
      date: DateTime(2026, 8, 12),
      custodian: UserRole.parentB,
      handoverTime: '16:00',
    );

    test('with you + plural', () {
      expect(
        dashboardCustodyHeading(
          childSubject: 'dzieci',
          todayCustodian: UserRole.parentA,
          viewerRole: UserRole.parentA,
          nextHandover: handover,
        ),
        'dzieci są z Tobą do środy 16:00',
      );
    });

    test('at other parent', () {
      expect(
        dashboardCustodyHeading(
          childSubject: 'Zosia',
          todayCustodian: UserRole.parentB,
          viewerRole: UserRole.parentA,
          nextHandover: handover,
        ),
        'Zosia jest u taty do środy 16:00',
      );
    });
  });

  group('dashboardFinanceMeta', () {
    test('matches baseline pending display', () {
      expect(
        dashboardFinanceMeta(pendingCount: 2, totalPending: 173.75),
        '2 do akceptacji · 173,75 zł',
      );
    });
  });

  group('dashboardEyebrowLabel', () {
    test('Teal v7: DZIŚ only', () {
      expect(dashboardEyebrowLabel(DateTime(2026, 8, 10)), 'DZIŚ');
      expect(
        dashboardEyebrowLabel(DateTime(2026, 8, 10), languageCode: 'en'),
        'TODAY',
      );
    });
  });
}
