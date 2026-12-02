import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/repositories/finance_repository.dart';
import 'package:coparentes/features/finance/finance_view_math.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/finance_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Expense _e({
  required String id,
  required double amount,
  required String paidBy,
  required ExpenseStatus status,
  List<String> childIds = const [],
  DateTime? date,
  String category = 'Szkoła',
}) {
  return Expense(
    id: id,
    title: id,
    amount: amount,
    category: category,
    childIds: childIds,
    paidBy: paidBy,
    splitRatio: 0.5,
    date: date ?? DateTime(2026, 11, 10),
    status: status,
    hash: id,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('roundToGrosze', () {
    test('rounds to 0.01 (grosze)', () {
      // Avoid binary .x05 edge cases; assert stable 2-decimal rounding.
      expect(roundToGrosze(10.126), 10.13);
      expect(roundToGrosze(10.124), 10.12);
      expect(roundToGrosze(12.3456), 12.35);
      expect(roundToGrosze(-10.126), -10.13);
    });
  });

  group('row effects == existing signed balance', () {
    late FinanceProvider finance;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      finance = FinanceProvider(
        repository: FinanceRepository(
          apiClient: AppApiClient(baseUrl: 'http://127.0.0.1:0/api'),
          offlineStore: OfflineStore(preferences: preferences),
        ),
      );
    });

    test('demo seed: sum counting effects == signedBalanceForUser', () {
      finance.initializeSampleData();
      const viewer = 'user_demo_parent_a';
      const a = 'user_demo_parent_a';
      const b = 'user_demo_parent_b';

      final signed = finance.signedBalanceForUser(
        userId: viewer,
        parentAId: a,
        parentBId: b,
      );
      final sum = sumCountingRowEffects(
        expenses: finance.expenses,
        viewerId: viewer,
      );
      expect(sum, closeTo(signed, 0.0001));
      expect(sum, closeTo(280.0, 0.0001));
    });

    test('fixture Kinga/Lukasz: effects sum to signed balance', () {
      finance.debugReplaceExpenses([
        _e(
          id: 'ubrania',
          amount: 500,
          paidBy: 'kinga',
          status: ExpenseStatus.accepted,
        ),
        _e(
          id: 'szkola',
          amount: 1100,
          paidBy: 'lukasz',
          status: ExpenseStatus.accepted,
        ),
        _e(
          id: 'pending',
          amount: 999,
          paidBy: 'lukasz',
          status: ExpenseStatus.pending,
        ),
        _e(
          id: 'disputed',
          amount: 50,
          paidBy: 'kinga',
          status: ExpenseStatus.disputed,
        ),
      ]);

      final signed = finance.signedBalanceForUser(
        userId: 'kinga',
        parentAId: 'kinga',
        parentBId: 'lukasz',
      );
      expect(
        sumCountingRowEffects(
          expenses: finance.expenses,
          viewerId: 'kinga',
        ),
        closeTo(signed, 0.0001),
      );
      expect(signed, closeTo(-600.0, 0.0001));
    });

    test('settled still counts in effect sum (matches provider)', () {
      finance.debugReplaceExpenses([
        _e(
          id: 'a',
          amount: 500,
          paidBy: 'kinga',
          status: ExpenseStatus.settled,
        ),
        _e(
          id: 'b',
          amount: 1100,
          paidBy: 'lukasz',
          status: ExpenseStatus.accepted,
        ),
      ]);
      final signed = finance.signedBalanceForUser(
        userId: 'kinga',
        parentAId: 'kinga',
        parentBId: 'lukasz',
      );
      expect(
        sumCountingRowEffects(
          expenses: finance.expenses,
          viewerId: 'kinga',
        ),
        closeTo(signed, 0.0001),
      );
    });
  });

  group('multi-child buckets', () {
    test('empty or multi childIds → Wszystkie bucket; single stays', () {
      final expenses = [
        _e(
          id: 'one',
          amount: 100,
          paidBy: 'a',
          status: ExpenseStatus.accepted,
          childIds: const ['child_1'],
        ),
        _e(
          id: 'shared-empty',
          amount: 50,
          paidBy: 'a',
          status: ExpenseStatus.accepted,
          childIds: const [],
        ),
        _e(
          id: 'multi',
          amount: 80,
          paidBy: 'b',
          status: ExpenseStatus.accepted,
          childIds: const ['child_1', 'child_2'],
        ),
      ];
      final totals = perChildTotals(monthCountingExpenses: expenses);
      expect(totals['child_1'], closeTo(100, 0.0001));
      expect(totals[kAllChildrenBucketId], closeTo(130, 0.0001));
      expect(totals.containsKey('child_2'), isFalse);
      expect(
        monthTotalAmount(expenses),
        closeTo(230, 0.0001),
      );
    });
  });

  group('empty month + categories', () {
    test('empty month yields zero total and no shares', () {
      final month = DateTime(2026, 1);
      final inMonth = expensesInMonth(const [], month, onlyCountingStatuses: true);
      expect(monthTotalAmount(inMonth), 0);
      expect(categoryShares(inMonth), isEmpty);
      expect(
        whoPaidSplit(
          monthCountingExpenses: inMonth,
          parentAId: 'a',
          parentBId: 'b',
        ),
        (paidByA: 0.0, paidByB: 0.0),
      );
    });

    test('category percents sum sensibly', () {
      final expenses = [
        _e(
          id: 's',
          amount: 75,
          paidBy: 'a',
          status: ExpenseStatus.accepted,
          category: 'Szkoła',
        ),
        _e(
          id: 'z',
          amount: 25,
          paidBy: 'b',
          status: ExpenseStatus.accepted,
          category: 'Zdrowie',
        ),
      ];
      final shares = categoryShares(expenses);
      expect(shares.first.category, 'Szkoła');
      expect(shares.first.percent, closeTo(75, 0.0001));
      expect(shares.last.percent, closeTo(25, 0.0001));
    });
  });

  group('copy helpers', () {
    test('balanceSentence variants', () {
      expect(
        balanceSentence(signedBalance: 10, otherFirstName: 'Marek'),
        'Marek ma Ci oddać',
      );
      expect(
        balanceSentence(signedBalance: -10, otherFirstName: 'Marek'),
        'Masz oddać Marek',
      );
      expect(
        balanceSentence(signedBalance: 0, otherFirstName: 'Marek'),
        'Jesteście rozliczeni',
      );
    });

    test('status display labels', () {
      expect(
        financeStatusDisplayLabel(ExpenseStatus.pending),
        'Do akceptacji',
      );
      expect(
        financeStatusDisplayLabel(ExpenseStatus.settled),
        'Oddane',
      );
      expect(
        financeStatusDisplayLabel(ExpenseStatus.disputed),
        'Sporny',
      );
    });

    test('formatZloty never drops grosze grouping', () {
      expect(formatZloty(12345.67), '12 345,67 zł');
      expect(formatZloty(0), '0,00 zł');
    });
  });
}
