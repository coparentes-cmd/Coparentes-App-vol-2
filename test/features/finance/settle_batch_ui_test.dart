import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/repositories/finance_repository.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/finance_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  test('acceptedUnsettledPaidBy returns only accepted paid by viewer', () {
    finance.debugReplaceExpenses([
      Expense(
        id: '1',
        title: 'A',
        amount: 10,
        category: 'Szkoła',
        paidBy: 'u1',
        splitRatio: 0.5,
        date: DateTime(2026, 1, 1),
        status: ExpenseStatus.accepted,
        hash: 'h1',
      ),
      Expense(
        id: '2',
        title: 'B',
        amount: 20,
        category: 'Szkoła',
        paidBy: 'u2',
        splitRatio: 0.5,
        date: DateTime(2026, 1, 2),
        status: ExpenseStatus.accepted,
        hash: 'h2',
      ),
      Expense(
        id: '3',
        title: 'C',
        amount: 30,
        category: 'Szkoła',
        paidBy: 'u1',
        splitRatio: 0.5,
        date: DateTime(2026, 1, 3),
        status: ExpenseStatus.settled,
        hash: 'h3',
      ),
    ]);

    final list = finance.acceptedUnsettledPaidBy('u1');
    expect(list.map((e) => e.id), ['1']);
  });

  test('Settlement minutesLeftAt clamps within undo window', () {
    final created = DateTime.utc(2026, 1, 1, 12);
    final s = Settlement(
      id: 's1',
      workspaceId: 'w',
      createdById: 'u1',
      createdAt: created,
      expenseIds: const ['1'],
      total: 10,
      undoExpiresAt: created.add(const Duration(hours: 1)),
    );
    expect(s.minutesLeftAt(created.add(const Duration(minutes: 1))), 59);
    expect(s.isUndoAvailableAt(created.add(const Duration(hours: 2))), isFalse);
  });
}
