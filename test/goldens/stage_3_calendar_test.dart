import 'dart:typed_data';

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
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:coparentes/utils/demo_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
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

  setUpAll(() {
    previousComparator = goldenFileComparator;
    final base = goldenFileComparator;
    if (base is LocalFileComparator) {
      goldenFileComparator = _TolerantGoldenComparator(
        Uri.parse('${base.basedir}/stage_3_calendar_test.dart'),
        maxDiffPercent: 0.06, // Linux CI font raster (jak stage_r2)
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

  Future<void> pumpCalendar(
    WidgetTester tester, {
    required double width,
    required double textScale,
    required String name,
    CalendarViewMode mode = CalendarViewMode.month,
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
      MediaQuery(
        data: MediaQueryData(
          size: Size(width, 844),
          textScaler: TextScaler.linear(textScale),
        ),
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider<AppProvider>.value(value: app),
            ChangeNotifierProvider<CalendarProvider>.value(value: calendar),
            ChangeNotifierProvider<FinanceProvider>.value(value: finance),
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
            theme: AppTheme.buildLight(BrandTokens.action),
            home: Scaffold(
              body: CalendarScreen(focusDay: DemoTime.now()),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    if (mode == CalendarViewMode.week) {
      await tester.tap(find.text('Tydzień'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('stage_3/$name.png'),
    );
  }

  group('Stage 3 Calendar goldens', () {
    testWidgets('month 390@1.0', (tester) async {
      await pumpCalendar(
        tester,
        width: 390,
        textScale: 1.0,
        name: 'calendar_month_390',
      );
    });

    testWidgets('week 390@1.0', (tester) async {
      await pumpCalendar(
        tester,
        width: 390,
        textScale: 1.0,
        name: 'calendar_week_390',
        mode: CalendarViewMode.week,
      );
    });

    testWidgets('month 360@1.0', (tester) async {
      await pumpCalendar(
        tester,
        width: 360,
        textScale: 1.0,
        name: 'calendar_month_360',
      );
    });

    testWidgets('month 430@1.0', (tester) async {
      await pumpCalendar(
        tester,
        width: 430,
        textScale: 1.0,
        name: 'calendar_month_430',
      );
    });

    testWidgets('month 390@1.3', (tester) async {
      await pumpCalendar(
        tester,
        width: 390,
        textScale: 1.3,
        name: 'calendar_month_390_ts13',
      );
    });

    testWidgets('month 390@2.0', (tester) async {
      await pumpCalendar(
        tester,
        width: 390,
        textScale: 2.0,
        name: 'calendar_month_390_ts20',
      );
    });
  });
}
