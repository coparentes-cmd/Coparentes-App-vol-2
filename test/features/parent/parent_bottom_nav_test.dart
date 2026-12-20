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
import 'package:coparentes/features/parent/parent_dashboard.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/providers/documents_provider.dart';
import 'package:coparentes/providers/offline_sync_provider.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:coparentes/widgets/parent_bottom_nav_bar.dart';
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

  testWidgets('ParentBottomNavBar reports same indexes as Material BNB',
      (tester) async {
    final taps = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ParentBottomNavBar(
            currentIndex: 0,
            onTap: taps.add,
            destinations: const [
              ParentBottomNavDestination(
                label: 'Start',
                icon: Icons.dashboard_outlined,
                activeIcon: Icons.dashboard,
              ),
              ParentBottomNavDestination(
                label: 'Czat',
                icon: Icons.chat_bubble_outline,
                activeIcon: Icons.chat_bubble,
              ),
              ParentBottomNavDestination(
                label: 'Kalendarz',
                icon: Icons.calendar_month_outlined,
                activeIcon: Icons.calendar_month,
              ),
              ParentBottomNavDestination(
                label: 'Finanse',
                icon: Icons.account_balance_wallet_outlined,
                activeIcon: Icons.account_balance_wallet,
              ),
              ParentBottomNavDestination(
                label: 'Dokumenty',
                icon: Icons.folder_open_outlined,
                activeIcon: Icons.folder_open,
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Czat'));
    await tester.tap(find.bySemanticsLabel('Kalendarz'));
    await tester.tap(find.bySemanticsLabel('Finanse'));
    await tester.tap(find.bySemanticsLabel('Dokumenty'));
    await tester.tap(find.bySemanticsLabel('Start'));
    expect(taps, [1, 2, 3, 4, 0]);
  });

  testWidgets('ParentDashboard tab taps keep Start/Czat/Cal/Fin/Docs indexes',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final offlineSync = await _pumpParentDashboard(tester);

    IndexedStack stack() =>
        tester.widget<IndexedStack>(find.byType(IndexedStack).first);

    expect(stack().index, 0);

    Future<void> tapTab(String label) async {
      await tester.tap(
        find.descendant(
          of: find.byType(ParentBottomNavBar),
          matching: find.bySemanticsLabel(label),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    await tapTab('Czat');
    expect(stack().index, 1);

    await tapTab('Kalendarz');
    expect(stack().index, 2);

    await tapTab('Finanse');
    expect(stack().index, 3);

    await tapTab('Dokumenty');
    expect(stack().index, 4);

    await tapTab('Start');
    expect(stack().index, 0);

    offlineSync.dispose();
  });

  testWidgets('wide parent rail shows icons without a filled indicator',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final offlineSync = await _pumpParentDashboard(tester);

    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.useIndicator, isFalse);
    expect(find.byType(NavigationRail), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Czat'),
      ),
    );
    await tester.pump();
    expect(
      tester.widget<IndexedStack>(find.byType(IndexedStack).first).index,
      1,
    );

    offlineSync.dispose();
  });
}

Future<OfflineSyncProvider> _pumpParentDashboard(WidgetTester tester) async {
  final preferences = await SharedPreferences.getInstance();
  final offlineStore = OfflineStore(preferences: preferences);
  await offlineStore.initialize();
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
  final documentsRepository = DocumentsRepository(
    apiClient: apiClient,
    offlineStore: offlineStore,
  );
  final documents = DocumentsProvider(repository: documentsRepository);
  final offlineSync = OfflineSyncProvider(
    apiClient: apiClient,
    messagingRepository: MessagingRepository(
      apiClient: apiClient,
      offlineStore: offlineStore,
    ),
    exportRepository: ExportRepository(
      apiClient: apiClient,
      offlineStore: offlineStore,
    ),
    calendarRepository: CalendarRepository(
      apiClient: apiClient,
      offlineStore: offlineStore,
    ),
    financeRepository: FinanceRepository(
      apiClient: apiClient,
      offlineStore: offlineStore,
    ),
    documentsRepository: documentsRepository,
    offlineStore: offlineStore,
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
        ChangeNotifierProvider<DocumentsProvider>.value(value: documents),
        ChangeNotifierProvider<OfflineSyncProvider>.value(value: offlineSync),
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
        home: const ParentDashboard(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return offlineSync;
}
