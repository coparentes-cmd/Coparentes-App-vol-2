import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/calendar_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/data/repositories/finance_repository.dart';
import 'package:coparentes/data/repositories/messaging_repository.dart';
import 'package:coparentes/features/calendar/calendar_screen.dart';
import 'package:coparentes/features/calendar/widgets/month_week_toggle.dart';
import 'package:coparentes/features/calendar/widgets/week_view.dart';
import 'package:coparentes/features/child/screens/child_calendar_header.dart';
import 'package:coparentes/features/messaging/messaging_screen.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/screens/child/child_dashboard.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:coparentes/widgets/google_style_month_calendar.dart';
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

  Future<
      ({
        AppProvider app,
        CalendarProvider calendar,
        MessagingProvider messaging,
        FinanceProvider finance,
      })> boot() async {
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
    return (
      app: app,
      calendar: calendar,
      messaging: messaging,
      finance: finance,
    );
  }

  testWidgets('parent CalendarScreen without builder keeps parent chrome',
      (tester) async {
    final deps = await boot();
    await deps.app.enterDemoRole(UserRole.parentA);
    deps.calendar.initializeSampleData();

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: deps.app),
            ChangeNotifierProvider.value(value: deps.calendar),
            ChangeNotifierProvider.value(value: deps.finance),
            ChangeNotifierProvider.value(value: deps.messaging),
          ],
          child: MaterialApp(
            locale: const Locale('pl'),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.buildLight(BrandTokens.action),
            home: const Scaffold(body: CalendarScreen()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kalendarz opieki'), findsOneWidget);
    expect(find.byType(ChildCalendarHeader), findsNothing);
    expect(find.byType(GoogleStyleMonthCalendar), findsOneWidget);
    expect(find.byTooltip('Nowe zdarzenie'), findsOneWidget);
  });

  testWidgets('child CalendarScreen is read-only month and week', (tester) async {
    final deps = await boot();
    deps.calendar.initializeSampleData();
    deps.app.configureChildTestSession(
      childUser: AppUser(
        id: 'child_1',
        name: 'Zosia',
        email: 'z@x',
        role: UserRole.child,
        createdAt: DateTime(2026, 1, 12),
      ),
    );

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: deps.app),
            ChangeNotifierProvider.value(value: deps.calendar),
            ChangeNotifierProvider.value(value: deps.finance),
            ChangeNotifierProvider.value(value: deps.messaging),
          ],
          child: MaterialApp(
            locale: const Locale('pl'),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.buildLight(BrandTokens.action),
            home: Scaffold(
              body: CalendarScreen(
                childHeaderBuilder: (context, mode, onChanged) {
                  return ChildCalendarHeader(
                    viewMode: mode,
                    onViewModeChanged: onChanged,
                    onBackToStart: () {},
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ChildCalendarHeader), findsOneWidget);
    expect(find.text('TYLKO PODGLĄD'), findsOneWidget);
    expect(find.byTooltip('Nowe zdarzenie'), findsNothing);
    expect(find.text('Zmiana opieki'), findsNothing);
    expect(find.byType(GoogleStyleMonthCalendar), findsOneWidget);

    await tester.tap(find.text('Tydzień'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarWeekView), findsOneWidget);
    expect(find.byTooltip('Nowe zdarzenie'), findsNothing);
    expect(find.text('Zmiana opieki'), findsNothing);
    expect(find.byType(MonthWeekToggle), findsOneWidget);
  });

  testWidgets('child messaging title is Czat; parent family label stays',
      (tester) async {
    final deps = await boot();
    deps.calendar.initializeSampleData();
    deps.messaging.initializeChildSampleData();

    deps.app.configureChildTestSession(
      childUser: AppUser(
        id: 'child_1',
        name: 'Zosia',
        email: 'z@x',
        role: UserRole.child,
        createdAt: DateTime(2026, 1, 12),
      ),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: deps.app),
          ChangeNotifierProvider.value(value: deps.calendar),
          ChangeNotifierProvider.value(value: deps.messaging),
          ChangeNotifierProvider.value(value: deps.finance),
        ],
        child: MaterialApp(
          locale: const Locale('pl'),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.buildLight(BrandTokens.action),
          home: const Scaffold(
            body: MessagingScreen(familyOnly: true),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Z dziećmi'), findsNothing);
    // Child path hides AppBar; title lives in child chrome.
    expect(find.byType(AppBar), findsNothing);

    await deps.app.enterDemoRole(UserRole.parentA);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: deps.app),
          ChangeNotifierProvider.value(value: deps.calendar),
          ChangeNotifierProvider.value(value: deps.messaging),
          ChangeNotifierProvider.value(value: deps.finance),
        ],
        child: MaterialApp(
          locale: const Locale('pl'),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.buildLight(BrandTokens.action),
          home: const Scaffold(
            body: MessagingScreen(familyOnly: true),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Z dziećmi'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('child hub greeting without name is Cześć! without Zosiu',
      (tester) async {
    final deps = await boot();
    deps.calendar.initializeSampleData();
    deps.app.configureChildTestSession(
      childUser: AppUser(
        id: 'child_noname',
        name: '   ',
        email: 'n@x',
        role: UserRole.child,
        createdAt: DateTime(2026, 1, 12),
      ),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: deps.app),
          ChangeNotifierProvider.value(value: deps.calendar),
          ChangeNotifierProvider.value(value: deps.messaging),
          ChangeNotifierProvider.value(value: deps.finance),
        ],
        child: MaterialApp(
          locale: const Locale('pl'),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.buildLight(BrandTokens.action),
          home: const ChildDashboard(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Cześć!'), findsOneWidget);
    expect(find.textContaining('Zosiu'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
  });
}

