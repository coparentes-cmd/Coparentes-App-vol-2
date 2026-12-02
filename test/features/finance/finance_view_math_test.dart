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
  double splitRatio = 0.5,
  String currency = 'PLN',
  List<String> childIds = const [],
  DateTime? date,
  String category = 'Szkoła',
}) {
  return Expense(
    id: id,
    title: id,
    amount: amount,
    currency: currency,
    category: category,
    childIds: childIds,
    paidBy: paidBy,
    splitRatio: splitRatio,
    date: date ?? DateTime(2026, 11, 10),
    status: status,
    hash: id,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('roundToGrosze', () {
    test('rounds to 0.01 (grosze)', () {
      expect(roundToGrosze(10.126), 10.13);
      expect(roundToGrosze(10.124), 10.12);
      expect(roundToGrosze(12.3456), 12.35);
      expect(roundToGrosze(-10.126), -10.13);
    });
  });

  group('saldo: accepted + splitRatio', () {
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

    test('50/50: share is half amount', () {
      finance.debugReplaceExpenses([
        _e(
          id: 'a',
          amount: 100,
          paidBy: 'kinga',
          status: ExpenseStatus.accepted,
          splitRatio: 0.5,
        ),
      ]);
      expect(
        finance.signedBalanceForUser(
          userId: 'kinga',
          parentAId: 'kinga',
          parentBId: 'lukasz',
        ),
        closeTo(50, 0.0001),
      );
      expect(
        sumCountingRowEffects(expenses: finance.expenses, viewerId: 'kinga'),
        closeTo(50, 0.0001),
      );
    });

    test('70/30 paid by A: A is owed 30%', () {
      finance.debugReplaceExpenses([
        _e(
          id: 'a',
          amount: 100,
          paidBy: 'kinga',
          status: ExpenseStatus.accepted,
          splitRatio: 0.3,
        ),
      ]);
      expect(
        finance.signedBalanceForUser(
          userId: 'kinga',
          parentAId: 'kinga',
          parentBId: 'lukasz',
        ),
        closeTo(30, 0.0001),
      );
      expect(
        finance.signedBalanceForUser(
          userId: 'lukasz',
          parentAId: 'kinga',
          parentBId: 'lukasz',
        ),
        closeTo(-30, 0.0001),
      );
    });

    test('70/30 paid by B: critical — not 50/50', () {
      finance.debugReplaceExpenses([
        _e(
          id: 'b',
          amount: 100,
          paidBy: 'lukasz',
          status: ExpenseStatus.accepted,
          splitRatio: 0.3,
        ),
      ]);
      // B paid; other (A) share 30% → A owes B 30 → from A view −30.
      expect(
        finance.signedBalanceForUser(
          userId: 'kinga',
          parentAId: 'kinga',
          parentBId: 'lukasz',
        ),
        closeTo(-30, 0.0001),
      );
      expect(
        finance.signedBalanceForUser(
          userId: 'lukasz',
          parentAId: 'kinga',
          parentBId: 'lukasz',
        ),
        closeTo(30, 0.0001),
      );
    });

    test('settled excluded from saldo', () {
      finance.debugReplaceExpenses([
        _e(
          id: 'settled',
          amount: 500,
          paidBy: 'kinga',
          status: ExpenseStatus.settled,
          splitRatio: 0.5,
        ),
        _e(
          id: 'open',
          amount: 100,
          paidBy: 'lukasz',
          status: ExpenseStatus.accepted,
          splitRatio: 0.5,
        ),
      ]);
      expect(
        finance.signedBalanceForUser(
          userId: 'kinga',
          parentAId: 'kinga',
          parentBId: 'lukasz',
        ),
        closeTo(-50, 0.0001),
      );
    });

    test('pending outside saldo; pendingAcceptanceShareTotal', () {
      finance.debugReplaceExpenses([
        _e(
          id: 'p',
          amount: 200,
          paidBy: 'kinga',
          status: ExpenseStatus.pending,
          splitRatio: 0.5,
        ),
        _e(
          id: 'd',
          amount: 100,
          paidBy: 'lukasz',
          status: ExpenseStatus.disputed,
          splitRatio: 0.4,
        ),
      ]);
      expect(
        finance.signedBalanceForUser(
          userId: 'kinga',
          parentAId: 'kinga',
          parentBId: 'lukasz',
        ),
        closeTo(0, 0.0001),
      );
      expect(
        pendingAcceptanceShareTotal(expenses: finance.expenses),
        closeTo(140, 0.0001),
      );
    });

    test('two currencies are separate', () {
      finance.debugReplaceExpenses([
        _e(
          id: 'pln',
          amount: 100,
          paidBy: 'kinga',
          status: ExpenseStatus.accepted,
          splitRatio: 0.5,
          currency: 'PLN',
        ),
        _e(
          id: 'eur',
          amount: 80,
          paidBy: 'kinga',
          status: ExpenseStatus.accepted,
          splitRatio: 0.5,
          currency: 'EUR',
        ),
      ]);
      expect(
        finance.signedBalanceForUser(
          userId: 'kinga',
          parentAId: 'kinga',
          parentBId: 'lukasz',
          currency: 'PLN',
        ),
        closeTo(50, 0.0001),
      );
      expect(
        finance.signedBalanceForUser(
          userId: 'kinga',
          parentAId: 'kinga',
          parentBId: 'lukasz',
          currency: 'EUR',
        ),
        closeTo(40, 0.0001),
      );
      expect(
        sumCountingRowEffects(
          expenses: finance.expenses,
          viewerId: 'kinga',
          currency: 'EUR',
        ),
        closeTo(40, 0.0001),
      );
    });

    test('demo seed: effects match provider', () {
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
      expect(monthTotalAmount(expenses), closeTo(230, 0.0001));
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
  });
}
