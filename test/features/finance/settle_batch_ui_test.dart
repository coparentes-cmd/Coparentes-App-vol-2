import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/repositories/finance_repository.dart';
import 'package:coparentes/features/finance/finance_view_math.dart';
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

  test('Settlement minutesLeftAt clamps within undo window (fake clock)', () {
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
    expect(s.minutesLeftAt(created.add(const Duration(minutes: 59))), 1);
    expect(s.isUndoAvailableAt(created.add(const Duration(hours: 1))), isTrue);
    expect(
      s.isUndoAvailableAt(created.add(const Duration(hours: 1, milliseconds: 1))),
      isFalse,
    );
    expect(s.isUndoAvailableAt(created.add(const Duration(hours: 2))), isFalse);
  });

  test('undoableSettlements filters by fake clock', () {
    final created = DateTime.utc(2026, 1, 1, 12);
    final live = Settlement(
      id: 'live',
      workspaceId: 'w',
      createdById: 'u1',
      createdAt: created,
      expenseIds: const ['1'],
      total: 10,
      undoExpiresAt: created.add(const Duration(hours: 1)),
    );
    final expired = Settlement(
      id: 'old',
      workspaceId: 'w',
      createdById: 'u1',
      createdAt: created.subtract(const Duration(hours: 2)),
      expenseIds: const ['2'],
      total: 20,
      undoExpiresAt: created.subtract(const Duration(hours: 1)),
    );
    finance.debugReplaceSettlements([live, expired], batchEnabled: true);
    expect(
      finance.undoableSettlements(now: created.add(const Duration(minutes: 30))).map((s) => s.id),
      ['live'],
    );
    expect(
      finance.undoableSettlements(now: created.add(const Duration(hours: 2))),
      isEmpty,
    );
  });

  test('settleBatchActionEnabled: offline disables only when flag ON', () {
    expect(
      settleBatchActionEnabled(settleBatchEnabled: true, isOnline: false),
      isFalse,
    );
    expect(
      settleBatchActionEnabled(settleBatchEnabled: true, isOnline: true),
      isTrue,
    );
    expect(
      settleBatchActionEnabled(settleBatchEnabled: false, isOnline: false),
      isTrue,
    );
  });

  group('settleBatchErrorMessage', () {
    String fallback(Object error, {required String fallback}) => fallback;

    final expenses = [
      Expense(
        id: 'exp1',
        title: 'Dentysta',
        amount: 100,
        category: 'Zdrowie',
        paidBy: 'u1',
        splitRatio: 0.5,
        date: DateTime(2026, 1, 1),
        status: ExpenseStatus.settled,
        hash: 'h',
      ),
    ];

    test('404 → legacy fallback copy', () {
      expect(
        settleBatchErrorMessage(
          const ApiException(404, 'not_found'),
          expenses,
          fallbackMapper: fallback,
        ),
        'Rozliczenie zbiorcze jest wyłączone. Użyj oznaczenia pojedynczego wydatku.',
      );
    });

    test('410 → final after 1 hour', () {
      expect(
        settleBatchErrorMessage(
          const ApiException(410, 'gone'),
          expenses,
          fallbackMapper: fallback,
        ),
        'Rozliczenie jest ostateczne (minęła 1 godzina).',
      );
    });

    test('409 with conflictingIds uses expense title', () {
      expect(
        settleBatchErrorMessage(
          const ApiException(
            409,
            'undo_conflict',
            data: {
              'conflictingIds': ['exp1'],
            },
          ),
          expenses,
          fallbackMapper: fallback,
        ),
        'Nie można cofnąć: wydatek Dentysta został zmieniony',
      );
    });

    test('409 without ids → refresh copy', () {
      expect(
        settleBatchErrorMessage(
          const ApiException(409, 'settle_conflict'),
          expenses,
          fallbackMapper: fallback,
        ),
        'Nie można dokończyć rozliczenia — któryś wydatek się zmienił. Odświeżono listę.',
      );
    });
  });
}
