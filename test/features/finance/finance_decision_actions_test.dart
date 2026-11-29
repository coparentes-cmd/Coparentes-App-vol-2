import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/calendar_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/data/repositories/finance_repository.dart';
import 'package:coparentes/data/repositories/messaging_repository.dart';
import 'package:coparentes/features/finance/finance_screen.dart';
import 'package:coparentes/features/finance/widgets/dispute_expense_sheet.dart';
import 'package:coparentes/features/finance/widgets/finance_expense_row.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Expense _pendingOther() => Expense(
      id: 'exp_other',
      title: 'Leki – test',
      amount: 50,
      category: 'Zdrowie',
      childIds: const ['child_001'],
      paidBy: 'user_demo_parent_b',
      splitRatio: 0.5,
      date: DateTime(2026, 11, 1),
      status: ExpenseStatus.pending,
      hash: 'h1',
    );

Expense _pendingMine() => Expense(
      id: 'exp_mine',
      title: 'Dentysta – test',
      amount: 100,
      category: 'Zdrowie',
      childIds: const ['child_001'],
      paidBy: 'user_demo_parent_a',
      splitRatio: 0.5,
      date: DateTime(2026, 11, 2),
      status: ExpenseStatus.pending,
      hash: 'h2',
    );

Future<void> _pumpFinanceOverview(
  WidgetTester tester, {
  required UserRole role,
}) async {
  SharedPreferences.setMockInitialValues({});
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (call) async => null,
  );

  // Tall surface so Do decyzji (above month who-paid Row) builds without
  // scrolling into the known Stage-4 who-paid overflow at ~390px width.
  await tester.binding.setSurfaceSize(const Size(430, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  final preferences = await SharedPreferences.getInstance();
  final offlineStore = OfflineStore(preferences: preferences);
  final apiClient = AppApiClient(baseUrl: 'http://127.0.0.1:0/api');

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
  final calendar = CalendarProvider(
    repository: CalendarRepository(
      apiClient: apiClient,
      offlineStore: offlineStore,
    ),
  );
  final finance = FinanceProvider(
    repository: FinanceRepository(
      apiClient: apiClient,
      offlineStore: offlineStore,
    ),
  );
  final messaging = MessagingProvider(
    repository: MessagingRepository(
      apiClient: apiClient,
      offlineStore: offlineStore,
    ),
  );

  await app.enterDemoRole(role);
  finance.initializeSampleData();
  calendar.initializeSampleData();
  messaging.initializeSampleData();

  await tester.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(size: Size(430, 1600)),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<AppProvider>.value(value: app),
          ChangeNotifierProvider<CalendarProvider>.value(value: calendar),
          ChangeNotifierProvider<FinanceProvider>.value(value: finance),
          ChangeNotifierProvider<MessagingProvider>.value(value: messaging),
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
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Do decyzji: pending from other parent shows Accept + dispute; own shows waiting',
    (tester) async {
      await _pumpFinanceOverview(tester, role: UserRole.parentA);

      expect(find.text('Do decyzji'), findsOneWidget);
      expect(find.text('Akceptuj'), findsWidgets);
      expect(find.text('Oznacz jako sporny'), findsWidgets);
      expect(find.textContaining('Oczekuje na akceptację od'), findsWidgets);
      expect(find.textContaining('Marek'), findsWidgets);
    },
  );

  testWidgets('Do decyzji: Sporny opens existing dispute sheet', (tester) async {
    await _pumpFinanceOverview(tester, role: UserRole.parentA);

    final dispute = find.text('Oznacz jako sporny').first;
    await tester.ensureVisible(dispute);
    await tester.tap(dispute);
    await tester.pumpAndSettle();

    expect(find.byType(DisputeExpenseSheet), findsOneWidget);
    expect(find.text('Zgłoś spór'), findsWidgets); // title + submit
    expect(find.text('Powód sporu'), findsOneWidget);
  });

  testWidgets('FinanceExpenseRow: Accept callback fires', (tester) async {
    var accepted = false;
    final expense = _pendingOther();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildLight(BrandTokens.action),
        locale: const Locale('pl'),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: FinanceExpenseRow(
            expense: expense,
            viewerId: 'user_demo_parent_a',
            childLabel: 'Zosia',
            payerLabel: 'Marek',
            onTap: () {},
            onAccept: () => accepted = true,
            onDispute: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ElevatedButton), findsOneWidget);
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
    expect(accepted, isTrue);
  });

  testWidgets('FinanceExpenseRow: waiting label without action buttons', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildLight(BrandTokens.action),
        locale: const Locale('pl'),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: FinanceExpenseRow(
            expense: _pendingMine(),
            viewerId: 'user_demo_parent_a',
            childLabel: 'Zosia',
            payerLabel: 'Ty',
            waitingLabel: 'Oczekuje na akceptację od Marek',
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Oczekuje na akceptację od Marek'), findsOneWidget);
    expect(find.text('Akceptuj'), findsNothing);
    expect(find.text('Oznacz jako sporny'), findsNothing);
  });

  testWidgets('Observer: no Accept / dispute on overview Do decyzji', (
    tester,
  ) async {
    await _pumpFinanceOverview(tester, role: UserRole.observer);

    expect(find.text('Do decyzji'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Oznacz jako sporny'), findsNothing);
    expect(find.text('Akceptuj'), findsNothing);
  });
}
