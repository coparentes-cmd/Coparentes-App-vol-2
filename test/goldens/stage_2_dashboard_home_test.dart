import 'dart:typed_data';

import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/calendar_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/data/repositories/finance_repository.dart';
import 'package:coparentes/data/repositories/messaging_repository.dart';
import 'package:coparentes/features/parent/widgets/dashboard_home.dart';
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
        Uri.parse('${base.basedir}/stage_2_dashboard_home_test.dart'),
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

  Future<void> pumpStart(
    WidgetTester tester, {
    required double width,
    required double textScale,
    required String name,
    required UserRole forceCustodian,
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

    final allParent = CustodyWeekPattern({
      for (final key in const [
        'monday',
        'tuesday',
        'wednesday',
        'thursday',
        'friday',
        'saturday',
        'sunday',
      ])
        key: forceCustodian,
    });
    calendar.proposeScheduleDemo(
      proposedById: 'user_demo_parent_a',
      patternType: CustodySchedulePattern.customWeek,
      startDate: DemoTime.demoDay.subtract(const Duration(days: 30)),
      weekA: allParent,
      weekB: allParent,
      weekInterval: 1,
      handoverTime: '16:00',
      handoverLocation: 'Szkoła SP nr 15',
    );
    await calendar.respondToScheduleDemo(
      approve: true,
      approvedById: 'user_demo_parent_b',
    );

    late final BuildContext precacheContext;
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
            home: Builder(
              builder: (context) {
                precacheContext = context;
                return DashboardHome(
                  onOpenCalendarDay: (_) {},
                  onOpenChatThread: (_) {},
                  onOpenFinanceExpense: (_) {},
                  onOpenChatCategory: (_) {},
                  onOpenMessagingTab: () {},
                  onOpenFinanceTab: () {},
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/branding/logo_znak.png'),
        precacheContext,
      );
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('stage_2/$name.png'),
    );
  }

  group('Stage 2 Start goldens', () {
    testWidgets('custodian A 390@1.0', (tester) async {
      await pumpStart(
        tester,
        width: 390,
        textScale: 1.0,
        name: 'start_custodian_a_390',
        forceCustodian: UserRole.parentA,
      );
    });

    testWidgets('custodian B 390@1.0', (tester) async {
      await pumpStart(
        tester,
        width: 390,
        textScale: 1.0,
        name: 'start_custodian_b_390',
        forceCustodian: UserRole.parentB,
      );
    });

    testWidgets('360@1.0', (tester) async {
      await pumpStart(
        tester,
        width: 360,
        textScale: 1.0,
        name: 'start_360',
        forceCustodian: UserRole.parentA,
      );
    });

    testWidgets('430@1.0', (tester) async {
      await pumpStart(
        tester,
        width: 430,
        textScale: 1.0,
        name: 'start_430',
        forceCustodian: UserRole.parentA,
      );
    });

    testWidgets('390@1.3', (tester) async {
      await pumpStart(
        tester,
        width: 390,
        textScale: 1.3,
        name: 'start_390_ts13',
        forceCustodian: UserRole.parentA,
      );
    });

    testWidgets('390@2.0', (tester) async {
      await pumpStart(
        tester,
        width: 390,
        textScale: 2.0,
        name: 'start_390_ts20',
        forceCustodian: UserRole.parentA,
      );
    });
  });
}
