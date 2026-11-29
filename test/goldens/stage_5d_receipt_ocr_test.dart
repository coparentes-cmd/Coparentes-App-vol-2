import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/data/repositories/finance_repository.dart';
import 'package:coparentes/features/finance/widgets/add_expense_sheet.dart';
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
      goldenFileComparator = _TolerantGoldenComparator(
        Uri.parse('${base.basedir}/stage_5d_receipt_ocr_test.dart'),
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

  Future<void> pumpOcrSheet(
    WidgetTester tester, {
    required double width,
    required double textScale,
    required String goldenName,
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
    final finance = FinanceProvider(
      repository: FinanceRepository(
        apiClient: apiClient,
        offlineStore: offlineStore,
      ),
    );

    await app.enterDemoRole(UserRole.parentA);
    finance.initializeSampleData();

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: Size(width, 844),
          textScaler: TextScaler.linear(textScale),
        ),
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider<AppProvider>.value(value: app),
            ChangeNotifierProvider<FinanceProvider>.value(value: finance),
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
              body: SafeArea(
                child: AddExpenseSheet(initialOcrMode: true),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Wydatek z paragonu'), findsOneWidget);
    expect(
      find.text('Zrób zdjęcie paragonu albo dodaj z galerii'),
      findsWidgets,
    );
    expect(find.text('Zrób zdjęcie aparatem'), findsOneWidget);
    expect(find.text('Wybierz z galerii'), findsOneWidget);
    expect(find.textContaining('PDF'), findsNothing);

    await expectLater(
      find.byType(AddExpenseSheet),
      matchesGoldenFile('stage_5d/$goldenName.png'),
    );
  }

  testWidgets('ocr sheet 360@1.0', (tester) async {
    await pumpOcrSheet(
      tester,
      width: 360,
      textScale: 1.0,
      goldenName: 'add_expense_ocr_360',
    );
  });

  testWidgets('ocr sheet 390@1.0', (tester) async {
    await pumpOcrSheet(
      tester,
      width: 390,
      textScale: 1.0,
      goldenName: 'add_expense_ocr_390',
    );
  });

  testWidgets('ocr sheet 430@1.0', (tester) async {
    await pumpOcrSheet(
      tester,
      width: 430,
      textScale: 1.0,
      goldenName: 'add_expense_ocr_430',
    );
  });

  testWidgets('ocr sheet 390@1.3', (tester) async {
    await pumpOcrSheet(
      tester,
      width: 390,
      textScale: 1.3,
      goldenName: 'add_expense_ocr_390_ts13',
    );
  });

  testWidgets('ocr sheet 390@2.0', (tester) async {
    await pumpOcrSheet(
      tester,
      width: 390,
      textScale: 2.0,
      goldenName: 'add_expense_ocr_390_ts20',
    );
  });
}
