import 'dart:typed_data';

import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/calendar_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/data/repositories/messaging_repository.dart';
import 'package:coparentes/features/child/widgets/child_puzzle.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/providers/calendar_provider.dart';
import 'package:coparentes/providers/messaging_provider.dart';
import 'package:coparentes/screens/child/child_dashboard.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TolerantGoldenComparator extends LocalFileComparator {
  _TolerantGoldenComparator(super.testFile, {required this.maxDiffPercent});

  final double maxDiffPercent;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed) return true;
    if (result.diffPercent <= maxDiffPercent) return true;
    return super.compare(imageBytes, golden);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GoldenFileComparator previousComparator;

  setUpAll(() async {
    await initializeDateFormatting('pl_PL', null);
    previousComparator = goldenFileComparator;
    final base = goldenFileComparator;
    if (base is LocalFileComparator) {
      goldenFileComparator = _TolerantGoldenComparator(
        Uri.parse('${base.basedir}/stage_7b_child_screens_test.dart'),
        maxDiffPercent: 0.25,
      );
    }
  });

  tearDownAll(() {
    goldenFileComparator = previousComparator;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async => null,
    );
  });

  Future<void> pumpDestination(
    WidgetTester tester, {
    required double width,
    required double textScale,
    required String stoneLabel,
    required String goldenName,
    String? weekTap,
  }) async {
    await tester.binding.setSurfaceSize(Size(width, 844));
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
    final messaging = MessagingProvider(
      repository: MessagingRepository(
        apiClient: apiClient,
        offlineStore: offlineStore,
      ),
    );

    calendar.initializeSampleData();
    calendar.seedTodayTestEvent(title: 'Trening piłki');
    messaging.initializeChildSampleData();
    app.configureChildTestSession(
      childUser: AppUser(
        id: 'user_child_golden_7b',
        name: 'Franek',
        email: 'franek.demo@coparentes.app',
        role: UserRole.child,
        createdAt: DateTime.parse('2026-01-12T09:30:00.000'),
      ),
    );

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: Size(width, 844),
          textScaler: TextScaler.linear(textScale),
        ),
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider<AppProvider>.value(value: app),
            ChangeNotifierProvider<CalendarProvider>.value(value: calendar),
            ChangeNotifierProvider<MessagingProvider>.value(value: messaging),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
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
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final puzzle = find.byWidgetPredicate(
      (w) =>
          w is ChildPuzzle &&
          (w.label == stoneLabel || w.label.contains(stoneLabel)),
    );
    await tester.ensureVisible(puzzle.first);
    await tester.tap(puzzle.first, warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    if (weekTap != null) {
      final week = find.text(weekTap);
      await tester.ensureVisible(week);
      await tester.tap(week, warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
    }

    await expectLater(
      find.byType(ChildDashboard),
      matchesGoldenFile('stage_7b/$goldenName.png'),
    );
  }

  testWidgets('plan 360', (tester) async {
    await pumpDestination(
      tester,
      width: 360,
      textScale: 1.0,
      stoneLabel: 'Plan na dziś',
      goldenName: 'plan_360',
    );
  });

  testWidgets('plan 390', (tester) async {
    await pumpDestination(
      tester,
      width: 390,
      textScale: 1.0,
      stoneLabel: 'Plan na dziś',
      goldenName: 'plan_390',
    );
  });

  testWidgets('plan 430', (tester) async {
    await pumpDestination(
      tester,
      width: 430,
      textScale: 1.0,
      stoneLabel: 'Plan na dziś',
      goldenName: 'plan_430',
    );
  });

  testWidgets('plan 390 ts13', (tester) async {
    await pumpDestination(
      tester,
      width: 390,
      textScale: 1.3,
      stoneLabel: 'Plan na dziś',
      goldenName: 'plan_390_ts13',
    );
  });

  testWidgets('plan 390 ts20', (tester) async {
    await pumpDestination(
      tester,
      width: 390,
      textScale: 2.0,
      stoneLabel: 'Plan na dziś',
      goldenName: 'plan_390_ts20',
    );
  });

  testWidgets('calendar month 360', (tester) async {
    await pumpDestination(
      tester,
      width: 360,
      textScale: 1.0,
      stoneLabel: 'Kalendarz',
      goldenName: 'calendar_month_360',
    );
  });

  testWidgets('calendar month 390', (tester) async {
    await pumpDestination(
      tester,
      width: 390,
      textScale: 1.0,
      stoneLabel: 'Kalendarz',
      goldenName: 'calendar_month_390',
    );
  });

  testWidgets('calendar month 430', (tester) async {
    await pumpDestination(
      tester,
      width: 430,
      textScale: 1.0,
      stoneLabel: 'Kalendarz',
      goldenName: 'calendar_month_430',
    );
  });

  testWidgets('calendar month 390 ts13', (tester) async {
    await pumpDestination(
      tester,
      width: 390,
      textScale: 1.3,
      stoneLabel: 'Kalendarz',
      goldenName: 'calendar_month_390_ts13',
    );
  });

  testWidgets('calendar week 390', (tester) async {
    await pumpDestination(
      tester,
      width: 390,
      textScale: 1.0,
      stoneLabel: 'Kalendarz',
      goldenName: 'calendar_week_390',
      weekTap: 'Tydzień',
    );
  });

  testWidgets('calendar week 390 ts13', (tester) async {
    await pumpDestination(
      tester,
      width: 390,
      textScale: 1.3,
      stoneLabel: 'Kalendarz',
      goldenName: 'calendar_week_390_ts13',
      weekTap: 'Tydzień',
    );
  });

  testWidgets('chat 360', (tester) async {
    await pumpDestination(
      tester,
      width: 360,
      textScale: 1.0,
      stoneLabel: 'Czat',
      goldenName: 'chat_360',
    );
  });

  testWidgets('chat 390', (tester) async {
    await pumpDestination(
      tester,
      width: 390,
      textScale: 1.0,
      stoneLabel: 'Czat',
      goldenName: 'chat_390',
    );
  });

  testWidgets('chat 430', (tester) async {
    await pumpDestination(
      tester,
      width: 430,
      textScale: 1.0,
      stoneLabel: 'Czat',
      goldenName: 'chat_430',
    );
  });

  testWidgets('chat 390 ts13', (tester) async {
    await pumpDestination(
      tester,
      width: 390,
      textScale: 1.3,
      stoneLabel: 'Czat',
      goldenName: 'chat_390_ts13',
    );
  });

  testWidgets('list 360', (tester) async {
    await pumpDestination(
      tester,
      width: 360,
      textScale: 1.0,
      stoneLabel: 'Lista',
      goldenName: 'list_360',
    );
  });

  testWidgets('list 390', (tester) async {
    await pumpDestination(
      tester,
      width: 390,
      textScale: 1.0,
      stoneLabel: 'Lista',
      goldenName: 'list_390',
    );
  });

  testWidgets('list 430', (tester) async {
    await pumpDestination(
      tester,
      width: 430,
      textScale: 1.0,
      stoneLabel: 'Lista',
      goldenName: 'list_430',
    );
  });

  testWidgets('list 390 ts13', (tester) async {
    await pumpDestination(
      tester,
      width: 390,
      textScale: 1.3,
      stoneLabel: 'Lista',
      goldenName: 'list_390_ts13',
    );
  });

  testWidgets('list 390 ts20', (tester) async {
    await pumpDestination(
      tester,
      width: 390,
      textScale: 2.0,
      stoneLabel: 'Lista',
      goldenName: 'list_390_ts20',
    );
  });
}
