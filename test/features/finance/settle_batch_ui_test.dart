import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/calendar_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/data/repositories/documents_repository.dart';
import 'package:coparentes/data/repositories/export_repository.dart';
import 'package:coparentes/data/repositories/finance_repository.dart';
import 'package:coparentes/data/repositories/messaging_repository.dart';
import 'package:coparentes/features/finance/finance_screen.dart';
import 'package:coparentes/features/finance/finance_view_math.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/providers/finance_provider.dart';
import 'package:coparentes/providers/offline_sync_provider.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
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

  test('formatZloty uses currency code when not PLN', () {
    expect(formatZloty(10, currency: 'EUR'), '10,00 EUR');
    expect(formatZloty(10, currency: 'PLN'), '10,00 zł');
  });

  test('acceptedUnsettledPaidBy keeps a single currency', () {
    finance.debugReplaceExpenses([
      Expense(
        id: 'pln',
        title: 'PLN',
        amount: 10,
        currency: 'PLN',
        category: 'Szkoła',
        paidBy: 'u1',
        splitRatio: 0.5,
        date: DateTime(2026, 1, 2),
        status: ExpenseStatus.accepted,
        hash: 'h1',
      ),
      Expense(
        id: 'eur',
        title: 'EUR',
        amount: 20,
        currency: 'EUR',
        category: 'Szkoła',
        paidBy: 'u1',
        splitRatio: 0.5,
        date: DateTime(2026, 1, 1),
        status: ExpenseStatus.accepted,
        hash: 'h2',
      ),
    ]);
    expect(finance.acceptedUnsettledPaidBy('u1').map((e) => e.id), ['pln']);
  });

  testWidgets(
    'Rozlicz row is present but not tappable when batch flag ON and offline',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
        (call) async => null,
      );
      await tester.binding.setSurfaceSize(const Size(430, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final preferences = await SharedPreferences.getInstance();
      final offlineStore = OfflineStore(preferences: preferences);
      final apiClient = AppApiClient(baseUrl: 'http://127.0.0.1:0/api');
      final financeRepo = FinanceRepository(
        apiClient: apiClient,
        offlineStore: offlineStore,
      );
      final messagingRepo = MessagingRepository(
        apiClient: apiClient,
        offlineStore: offlineStore,
      );
      final calendarRepo = CalendarRepository(
        apiClient: apiClient,
        offlineStore: offlineStore,
      );
      final exportRepo = ExportRepository(
        apiClient: apiClient,
        offlineStore: offlineStore,
      );
      final documentsRepo = DocumentsRepository(
        apiClient: apiClient,
        offlineStore: offlineStore,
      );

      final app = AppProvider(
        authRepository: AuthRepository(
          apiClient: apiClient,
          preferences: preferences,
          offlineStore: offlineStore,
        ),
        consentRepository: ConsentRepository(apiClient: apiClient),
        pinLockStore: PinLockStore(preferences: preferences),
        preferences: preferences,
      );
      final calendar = CalendarProvider(repository: calendarRepo);
      final financeProvider = FinanceProvider(repository: financeRepo);
      final messaging = MessagingProvider(repository: messagingRepo);
      final offline = OfflineSyncProvider(
        apiClient: apiClient,
        messagingRepository: messagingRepo,
        exportRepository: exportRepo,
        calendarRepository: calendarRepo,
        financeRepository: financeRepo,
        documentsRepository: documentsRepo,
        offlineStore: offlineStore,
      );

      await app.enterDemoRole(UserRole.parentA);
      financeProvider.initializeSampleData();
      // Force accepted unpaid balance so Rozlicz shows, and enable batch flag.
      financeProvider.debugReplaceExpenses([
        Expense(
          id: 'acc1',
          title: 'Test accepted',
          amount: 100,
          category: 'Szkoła',
          paidBy: app.currentUser!.id,
          splitRatio: 0.5,
          date: DateTime(2026, 1, 1),
          status: ExpenseStatus.accepted,
          hash: 'h',
        ),
      ]);
      financeProvider.debugReplaceSettlements(const [], batchEnabled: true);
      calendar.initializeSampleData();
      messaging.initializeSampleData();

      // Dead baseUrl → ping fails → offline after initialize.
      await offline.initialize();
      expect(offline.isOnline, isFalse);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(430, 1600)),
          child: MultiProvider(
            providers: [
              ChangeNotifierProvider<AppProvider>.value(value: app),
              ChangeNotifierProvider<CalendarProvider>.value(value: calendar),
              ChangeNotifierProvider<FinanceProvider>.value(
                value: financeProvider,
              ),
              ChangeNotifierProvider<MessagingProvider>.value(value: messaging),
              ChangeNotifierProvider<OfflineSyncProvider>.value(value: offline),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.buildLight(BrandTokens.action),
              locale: const Locale('pl'),
              supportedLocales: const [Locale('pl'), Locale('en')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: const Scaffold(
                backgroundColor: BrandTokens.bg,
                body: FinanceScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final rozlicz = find.text('Rozlicz');
      expect(rozlicz, findsOneWidget);
      await tester.tap(rozlicz);
      await tester.pump();
      // Offline + flag ON → onTap null → no confirm dialog.
      expect(find.text('Liczba wydatków'), findsNothing);
      expect(find.text('Anuluj'), findsNothing);

      offline.dispose();
    },
  );
}
