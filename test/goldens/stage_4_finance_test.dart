import 'dart:typed_data';

import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/calendar_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/data/repositories/finance_repository.dart';
import 'package:coparentes/data/repositories/messaging_repository.dart';
import 'package:coparentes/features/finance/finance_screen.dart';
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
      // CI (ubuntu) vs macOS raster/font AA — Stage 4 serif UI ~3.5–4.8% drift.
      goldenFileComparator = _TolerantGoldenComparator(
        Uri.parse('${base.basedir}/stage_4_finance_test.dart'),
        maxDiffPercent: 0.06,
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

  Future<void> pumpFinance(
    WidgetTester tester, {
    required double width,
    required double textScale,
    required String goldenName,
    bool openList = false,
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
    finance.initializeSampleData();
    calendar.initializeSampleData();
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

    if (openList) {
      final all = find.text('Wszystkie');
      if (all.evaluate().isNotEmpty) {
        await tester.tap(all.first);
        await tester.pumpAndSettle();
      }
    }

    await expectLater(
      find.byType(FinanceScreen),
      matchesGoldenFile('stage_4/$goldenName.png'),
    );
  }

  group('Stage 4 Finance goldens', () {
    testWidgets('overview 360@1.0', (tester) async {
      await pumpFinance(
        tester,
        width: 360,
        textScale: 1.0,
        goldenName: 'finance_overview_360',
      );
    });

    testWidgets('overview 390@1.0', (tester) async {
      await pumpFinance(
        tester,
        width: 390,
        textScale: 1.0,
        goldenName: 'finance_overview_390',
      );
    });

    testWidgets('overview 430@1.0', (tester) async {
      await pumpFinance(
        tester,
        width: 430,
        textScale: 1.0,
        goldenName: 'finance_overview_430',
      );
    });

    testWidgets('overview 390@1.3', (tester) async {
      await pumpFinance(
        tester,
        width: 390,
        textScale: 1.3,
        goldenName: 'finance_overview_390_ts13',
      );
    });

    testWidgets('overview 390@2.0', (tester) async {
      await pumpFinance(
        tester,
        width: 390,
        textScale: 2.0,
        goldenName: 'finance_overview_390_ts20',
      );
    });

    testWidgets('list 390@1.0', (tester) async {
      await pumpFinance(
        tester,
        width: 390,
        textScale: 1.0,
        goldenName: 'finance_list_390',
        openList: true,
      );
    });
  });
}
