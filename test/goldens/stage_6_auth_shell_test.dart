import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/models/user_consent.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/calendar_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/data/repositories/documents_repository.dart';
import 'package:coparentes/data/repositories/export_repository.dart';
import 'package:coparentes/data/repositories/finance_repository.dart';
import 'package:coparentes/data/repositories/messaging_repository.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/providers/offline_sync_provider.dart';
import 'package:coparentes/screens/auth/role_selection_screen.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_text.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:coparentes/widgets/mobile_onboarding_chrome.dart';
import 'package:coparentes/widgets/registration_consent_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  late AppProvider appProvider;
  late OfflineSyncProvider offlineSync;

  setUpAll(() {
    previousComparator = goldenFileComparator;
    final base = goldenFileComparator;
    if (base is LocalFileComparator) {
      goldenFileComparator = _TolerantGoldenComparator(
        Uri.parse('${base.basedir}/stage_6_auth_shell_test.dart'),
        maxDiffPercent: 0.02,
      );
    }
  });

  tearDownAll(() {
    goldenFileComparator = previousComparator;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async => null,
    );
    final prefs = await SharedPreferences.getInstance();
    final offline = OfflineStore(preferences: prefs);
    await offline.initialize();
    final api = AppApiClient(baseUrl: 'http://127.0.0.1:0/api');
    appProvider = AppProvider(
      authRepository: AuthRepository(
        apiClient: api,
        preferences: prefs,
        offlineStore: offline,
      ),
      consentRepository: ConsentRepository(apiClient: api),
      pinLockStore: PinLockStore(preferences: prefs),
      preferences: prefs,
    );
    offlineSync = OfflineSyncProvider(
      apiClient: api,
      messagingRepository: MessagingRepository(apiClient: api, offlineStore: offline),
      exportRepository: ExportRepository(apiClient: api, offlineStore: offline),
      calendarRepository: CalendarRepository(apiClient: api, offlineStore: offline),
      financeRepository: FinanceRepository(apiClient: api, offlineStore: offline),
      documentsRepository: DocumentsRepository(apiClient: api, offlineStore: offline),
      offlineStore: offline,
    );
    for (var i = 0; i < 50 && appProvider.isInitializing; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
  });

  Future<void> pumpShell(
    WidgetTester tester, {
    required double width,
    required double textScale,
    required String name,
    required Widget home,
  }) async {
    await tester.binding.setSurfaceSize(Size(width, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: Size(width, 844),
          textScaler: TextScaler.linear(textScale),
        ),
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider<AppProvider>.value(value: appProvider),
            ChangeNotifierProvider<OfflineSyncProvider>.value(
              value: offlineSync,
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.buildLight(BrandTokens.action),
            home: home,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('stage_6/$name.png'),
    );
  }

  for (final width in [360.0, 390.0, 430.0]) {
    for (final scale in [1.0, 1.3]) {
      final tag = '${width.toInt()}_t${scale.toString().replaceAll('.', '')}';

      testWidgets('login shell $tag', (tester) async {
        await pumpShell(
          tester,
          width: width,
          textScale: scale,
          name: 'login_$tag',
          home: const RoleSelectionScreen(),
        );
      });

      testWidgets('consent panel $tag', (tester) async {
        final selections = {
          for (final t in ConsentType.values) t: t.isRequired,
        };
        await pumpShell(
          tester,
          width: width,
          textScale: scale,
          name: 'consent_$tag',
          home: Scaffold(
            backgroundColor: BrandTokens.bg,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Zgody',
                      style: BrandText.h2.copyWith(color: BrandTokens.ink),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: BrandTokens.paper,
                      child: RegistrationConsentPanel(
                        selections: selections,
                        onChanged: (_) {},
                        settingsExpanded: true,
                        onExpandSettings: () {},
                      ),
                    ),
                    const SizedBox(height: 14),
                    Builder(
                      builder: (context) => OnboardingInfoBox.trial(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      });
    }
  }

  testWidgets('login shell 390_t20', (tester) async {
    await pumpShell(
      tester,
      width: 390,
      textScale: 2.0,
      name: 'login_390_t20',
      home: const RoleSelectionScreen(),
    );
  });
}
