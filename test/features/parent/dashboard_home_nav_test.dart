import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/calendar_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/data/repositories/finance_repository.dart';
import 'package:coparentes/data/repositories/messaging_repository.dart';
import 'package:coparentes/features/parent/widgets/dashboard_home.dart';
import 'package:coparentes/features/parent/widgets/dashboard_nav_row.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async => null,
    );
  });

  testWidgets('Start rows navigate like today’s cards + show finance baseline',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    DateTime? openedDay;
    String? openedThread;
    String? openedExpense;
    String? openedCategory;
    var openedMessagingTab = false;
    var openedFinanceTab = false;

    await _pumpDashboard(
      tester,
      onOpenCalendarDay: (d) => openedDay = d,
      onOpenChatThread: (id) => openedThread = id,
      onOpenFinanceExpense: (id) => openedExpense = id,
      onOpenChatCategory: (c) => openedCategory = c,
      onOpenMessagingTab: () => openedMessagingTab = true,
      onOpenFinanceTab: () => openedFinanceTab = true,
    );

    expect(find.textContaining('dzieci są'), findsOneWidget);
    // Parent A: actionable pending only (matches Finanse), not all pending.
    expect(find.textContaining('1 do akceptacji · 33,75 zł'), findsOneWidget);
    expect(find.text('NAJBLIŻSZE'), findsOneWidget);

    final rows = find.byType(DashboardNavRow);
    expect(rows, findsNWidgets(4));

    await tester.tap(rows.at(0));
    await tester.pump();
    // Demo seed: newest parent thread is the empty „Wszystkie” inbox.
    // Start must open the unread conversation instead.
    expect(openedThread, 'thread_demo_001');
    expect(openedMessagingTab, isFalse);

    await tester.tap(rows.at(1));
    await tester.pump();
    expect(openedDay, isNotNull);

    await tester.tap(rows.at(2));
    await tester.pump();
    expect(openedExpense, isNotNull);
    expect(openedFinanceTab, isFalse);

    await tester.ensureVisible(rows.at(3));
    await tester.tap(rows.at(3));
    await tester.pump();
    expect(
      openedThread != null || openedCategory != null,
      isTrue,
    );

    await tester.ensureVisible(find.textContaining('Wszystkie'));
    await tester.tap(find.textContaining('Wszystkie'));
    await tester.pump();
    expect(openedDay, isNotNull);
  });
}

Future<void> _pumpDashboard(
  WidgetTester tester, {
  required ValueChanged<DateTime> onOpenCalendarDay,
  required ValueChanged<String> onOpenChatThread,
  required ValueChanged<String> onOpenFinanceExpense,
  required ValueChanged<String> onOpenChatCategory,
  required VoidCallback onOpenMessagingTab,
  required VoidCallback onOpenFinanceTab,
}) async {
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

  await app.enterDemoRole(UserRole.parentA);
  calendar.initializeSampleData();
  finance.initializeSampleData();
  messaging.initializeSampleData();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppProvider>.value(value: app),
        ChangeNotifierProvider<CalendarProvider>.value(value: calendar),
        ChangeNotifierProvider<FinanceProvider>.value(value: finance),
        ChangeNotifierProvider<MessagingProvider>.value(value: messaging),
      ],
      child: MaterialApp(
        locale: const Locale('pl'),
        supportedLocales: const [Locale('pl'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.buildLight(BrandTokens.action),
        home: Scaffold(
          body: DashboardHome(
            onOpenCalendarDay: onOpenCalendarDay,
            onOpenChatThread: onOpenChatThread,
            onOpenFinanceExpense: onOpenFinanceExpense,
            onOpenChatCategory: onOpenChatCategory,
            onOpenMessagingTab: onOpenMessagingTab,
            onOpenFinanceTab: onOpenFinanceTab,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}
