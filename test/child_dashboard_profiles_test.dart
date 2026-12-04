import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/data/repositories/calendar_repository.dart';
import 'package:coparentes/data/repositories/messaging_repository.dart';
import 'package:coparentes/features/child/widgets/child_puzzle.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/providers/messaging_provider.dart';
import 'package:coparentes/providers/calendar_provider.dart';
import 'package:coparentes/screens/child/child_dashboard.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/widgets/floating_bottom_nav_shell.dart';
import 'package:coparentes/widgets/parent_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Wspólne elementy UI panelu dziecka — bez personalizacji (powitanie).
class ChildDashboardSharedUi {
  final List<String> stoneLabels;
  final String? sleepLine;
  final List<String> planEventTitles;
  final String calendarTitle;
  final bool calendarHasSwapTab;
  final String familyChatSnippet;
  final String listEmptyMessage;

  const ChildDashboardSharedUi({
    required this.stoneLabels,
    required this.sleepLine,
    required this.planEventTitles,
    required this.calendarTitle,
    required this.calendarHasSwapTab,
    required this.familyChatSnippet,
    required this.listEmptyMessage,
  });

  @override
  bool operator ==(Object other) {
    return other is ChildDashboardSharedUi &&
        _listEquals(stoneLabels, other.stoneLabels) &&
        sleepLine == other.sleepLine &&
        _listEquals(planEventTitles, other.planEventTitles) &&
        calendarTitle == other.calendarTitle &&
        calendarHasSwapTab == other.calendarHasSwapTab &&
        familyChatSnippet == other.familyChatSnippet &&
        listEmptyMessage == other.listEmptyMessage;
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(stoneLabels),
        sleepLine,
        Object.hashAll(planEventTitles),
        calendarTitle,
        calendarHasSwapTab,
        familyChatSnippet,
        listEmptyMessage,
      );

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const createdAt = '2026-01-12T09:30:00.000';
  final childCreatedAt = DateTime.parse(createdAt);

  final zosia = AppUser(
    id: 'user_child_zosia',
    name: 'Zosia',
    email: 'zosia.demo@coparentes.app',
    role: UserRole.child,
    createdAt: childCreatedAt,
  );

  final tomek = AppUser(
    id: 'user_child_tomek',
    name: 'Tomek',
    email: 'tomek.demo@coparentes.app',
    role: UserRole.child,
    createdAt: childCreatedAt,
  );

  setUpAll(() async {
    await initializeDateFormatting('pl_PL', null);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ChildDashboard — spójność między profilami dziecka', () {
    testWidgets(
      'Zosia i Tomek widzą ten sam plan, kamienie, kalendarz i czat',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final zosiaUi = await _captureChildDashboard(tester, zosia);
        await _disposeDashboard(tester);
        final tomekUi = await _captureChildDashboard(tester, tomek);
        await _disposeDashboard(tester);

        expect(zosiaUi.greeting, 'Cześć, Zosia!');
        expect(tomekUi.greeting, 'Cześć, Tomek!');

        expect(zosiaUi.shared, tomekUi.shared);
        expect(zosiaUi.shared.planEventTitles, contains('Trening piłki'));
        expect(zosiaUi.shared.sleepLine, isNotNull);
        expect(zosiaUi.shared.calendarHasSwapTab, isFalse);
      },
    );
  });
}

class _CapturedChildUi {
  final String greeting;
  final ChildDashboardSharedUi shared;

  const _CapturedChildUi({
    required this.greeting,
    required this.shared,
  });
}

Future<_CapturedChildUi> _captureChildDashboard(
  WidgetTester tester,
  AppUser child,
) async {
  await _pumpChildDashboard(tester, child);

  final greetingFinder = find.textContaining('Cześć,');
  expect(greetingFinder, findsOneWidget);
  final greeting = tester.widget<Text>(greetingFinder).data!;

  expect(find.byType(BottomNavigationBar), findsNothing);
  // Hub with stones: no floating bottom nav.
  expect(find.byType(FloatingBottomNavShell), findsNothing);
  expect(find.byType(ParentBottomNavBar), findsNothing);
  expect(find.byIcon(Icons.settings), findsOneWidget);

  const expectedStones = ['Plan na dziś', 'Kalendarz', 'Czat', 'Lista'];
  expect(find.byType(ChildPuzzle), findsNWidgets(4));
  for (final label in expectedStones) {
    expect(find.text(label), findsWidgets);
  }

  String? sleepLine;
  final sleepFinder = find.textContaining('Dziś');
  if (sleepFinder.evaluate().isNotEmpty) {
    sleepLine = tester.widget<Text>(sleepFinder.first).data;
  }

  Future<void> tapPuzzle(String label) async {
    final puzzle = find.byWidgetPredicate(
      (w) => w is ChildPuzzle && w.label == label,
    );
    await tester.ensureVisible(puzzle.first);
    await tester.tap(puzzle.first, warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  await tapPuzzle('Plan na dziś');

  expect(find.text('Jak się dzisiaj czujesz?'), findsNothing);
  expect(find.textContaining('Trening piłki'), findsWidgets);
  expect(find.text('← Start'), findsOneWidget);
  expect(find.byType(FloatingBottomNavShell), findsOneWidget);
  expect(find.byType(ParentBottomNavBar), findsOneWidget);
  final planEventTitles = ['Trening piłki'];

  await tester.tap(find.text('← Start'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  expect(find.byType(FloatingBottomNavShell), findsNothing);

  await tapPuzzle('Kalendarz');

  final calendarTitle = find.text('Kalendarz');
  expect(calendarTitle, findsWidgets);
  expect(find.text('Kalendarz opieki'), findsNothing);
  expect(find.text('TYLKO PODGLĄD'), findsNothing);
  final calendarHasSwapTab = find.text('Prośby').evaluate().isNotEmpty;
  expect(find.text('Zmiana opieki'), findsNothing);
  expect(find.byTooltip('Nowe zdarzenie'), findsNothing);

  await tester.tap(find.text('← Start'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));

  await tapPuzzle('Czat');

  expect(find.text('Z dziećmi'), findsNothing);
  expect(find.text('Czat'), findsWidgets);

  final familyMessageFinder = find.textContaining('kolacji');
  expect(familyMessageFinder, findsWidgets);
  final familyChatSnippet =
      tester.widget<Text>(familyMessageFinder.first).data!;

  // Bottom nav: Czat → Plan → Lista → Kalendarz without ← Start.
  await tester.tap(find.byIcon(Icons.today_outlined));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  expect(find.textContaining('Trening piłki'), findsWidgets);

  await tester.tap(find.byIcon(Icons.format_list_bulleted_outlined));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));

  const listEmptyMessage = 'Lista jest tylko Twoja.';
  expect(find.text(listEmptyMessage), findsOneWidget);
  expect(find.text('Dodaj coś do listy'), findsOneWidget);
  // "+ Nowa" lives in the hamburger sheet, not always on the list screen.
  expect(find.byIcon(Icons.menu), findsOneWidget);
  await tester.tap(find.byIcon(Icons.menu));
  await tester.pumpAndSettle();
  expect(find.text('+ Nowa'), findsOneWidget);
  await tester.tap(find.byType(ModalBarrier).last);
  await tester.pumpAndSettle();

  await tester.tap(find.byIcon(Icons.calendar_month_outlined));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  expect(find.text('Kalendarz'), findsWidgets);
  expect(find.text('Kalendarz opieki'), findsNothing);

  return _CapturedChildUi(
    greeting: greeting,
    shared: ChildDashboardSharedUi(
      stoneLabels: expectedStones,
      sleepLine: sleepLine,
      planEventTitles: planEventTitles,
      calendarTitle: 'Kalendarz',
      calendarHasSwapTab: calendarHasSwapTab,
      familyChatSnippet: familyChatSnippet,
      listEmptyMessage: listEmptyMessage,
    ),
  );
}

Future<void> _disposeDashboard(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _pumpChildDashboard(WidgetTester tester, AppUser child) async {
  final preferences = await SharedPreferences.getInstance();
  final offlineStore = OfflineStore(preferences: preferences);
  final apiClient = AppApiClient(baseUrl: 'http://127.0.0.1:0/api');
  final calendarRepository = CalendarRepository(
    apiClient: apiClient,
    offlineStore: offlineStore,
  );
  final messagingRepository = MessagingRepository(
    apiClient: apiClient,
    offlineStore: offlineStore,
  );
  final authRepository = AuthRepository(
    apiClient: apiClient,
    preferences: preferences,
    offlineStore: offlineStore,
  );
  final consentRepository = ConsentRepository(apiClient: apiClient);

  final pinLockStore = PinLockStore(preferences: preferences);

  final appProvider = AppProvider(
    authRepository: authRepository,
    consentRepository: consentRepository,
    pinLockStore: pinLockStore,
    preferences: preferences,
  );
  final calendarProvider = CalendarProvider(repository: calendarRepository);
  final messagingProvider = MessagingProvider(repository: messagingRepository);

  calendarProvider.initializeSampleData();
  calendarProvider.seedTodayTestEvent(title: 'Trening piłki');
  messagingProvider.initializeChildSampleData();
  appProvider.configureChildTestSession(childUser: child);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppProvider>.value(value: appProvider),
        ChangeNotifierProvider<CalendarProvider>.value(value: calendarProvider),
        ChangeNotifierProvider<MessagingProvider>.value(
          value: messagingProvider,
        ),
      ],
      child: MaterialApp(
        locale: const Locale('pl'),
        supportedLocales: const [Locale('pl'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.buildLight(AppTheme.primaryTeal),
        home: const ChildDashboard(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}
