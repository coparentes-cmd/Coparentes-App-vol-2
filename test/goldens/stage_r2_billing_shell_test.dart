import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/screens/auth/paywall_screen.dart';
import 'package:coparentes/screens/auth/subscription_screen.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_text.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:coparentes/widgets/trial_ending_banner.dart';
import 'package:flutter/foundation.dart';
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

class _ShellAppProvider extends AppProvider {
  _ShellAppProvider({
    required super.authRepository,
    required super.consentRepository,
    required super.pinLockStore,
    required super.preferences,
  });

  AppUser? overrideUser;

  @override
  AppUser? get currentUser => overrideUser;

  @override
  bool get isDemoMode => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GoldenFileComparator previousComparator;
  late _ShellAppProvider app;

  setUpAll(() async {
    previousComparator = goldenFileComparator;
    final base = goldenFileComparator;
    if (base is LocalFileComparator) {
      goldenFileComparator = _TolerantGoldenComparator(
        Uri.parse('${base.basedir}/stage_r2_billing_shell_test.dart'),
        // 0.02 fails CI Linux on paywall 390@ts2.0 (~2.4% font AA); match stage_4/5.
        maxDiffPercent: 0.06,
      );
    }
    // Brand faces used by BrandText (not loaded in flutter_test_config yet).
    final hanken = FontLoader(BrandText.sans)
      ..addFont(rootBundle.load('assets/fonts/HankenGrotesk[wght].ttf'));
    await hanken.load();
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
    app = _ShellAppProvider(
      authRepository: AuthRepository(
        apiClient: api,
        preferences: prefs,
        offlineStore: offline,
      ),
      consentRepository: ConsentRepository(apiClient: api),
      pinLockStore: PinLockStore(preferences: prefs),
      preferences: prefs,
    );
    while (app.isInitializing) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
  });

  Future<void> pumpShell(
    WidgetTester tester, {
    required double width,
    required double textScale,
    required String name,
    required Widget home,
    required AppUser user,
    bool pretendIos = false,
  }) async {
    app.overrideUser = user;
    if (pretendIos) {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    }
    await tester.binding.setSurfaceSize(Size(width, 844));
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      debugDefaultTargetPlatformOverride = null;
    });

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: Size(width, 844),
          textScaler: TextScaler.linear(textScale),
        ),
        child: ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            theme: AppTheme.buildLight(BrandTokens.action),
            home: home,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('stage_r2/$name.png'),
    );
    debugDefaultTargetPlatformOverride = null;
  }

  final variants = <(double, double, String)>[
    (360, 1.0, '360'),
    (390, 1.0, '390'),
    (430, 1.0, '430'),
    (390, 1.3, '390_ts13'),
    (390, 2.0, '390_ts20'),
  ];

  final lockedUser = AppUser(
    id: 'p_locked',
    name: 'Parent',
    email: 'p@example.com',
    role: UserRole.parentA,
    billingStatus: BillingStatus.expired,
    billingSource: 'stripe',
    createdAt: DateTime.utc(2026, 1, 1),
  );

  final activeUser = AppUser(
    id: 'p_active',
    name: 'Parent',
    email: 'p@example.com',
    role: UserRole.parentA,
    billingStatus: BillingStatus.active,
    billingSource: 'stripe',
    currentPeriodEnd: DateTime.utc(2026, 12, 15),
    createdAt: DateTime.utc(2026, 1, 1),
  );

  final trialUser = AppUser(
    id: 'p_trial',
    name: 'Parent',
    email: 'p@example.com',
    role: UserRole.parentA,
    billingStatus: BillingStatus.trialing,
    trialEndsAt: DateTime.now().add(const Duration(days: 2)),
    createdAt: DateTime.utc(2026, 1, 1),
  );

  for (final (width, scale, tag) in variants) {
    testWidgets('paywall locked $tag', (tester) async {
      await pumpShell(
        tester,
        width: width,
        textScale: scale,
        name: 'paywall_locked_$tag',
        home: const PaywallScreen(),
        user: lockedUser,
      );
    });

    testWidgets('subscription active $tag', (tester) async {
      await pumpShell(
        tester,
        width: width,
        textScale: scale,
        name: 'subscription_active_$tag',
        home: const SubscriptionScreen(),
        user: activeUser,
      );
    });

    testWidgets('trial banner $tag', (tester) async {
      await pumpShell(
        tester,
        width: width,
        textScale: scale,
        name: 'trial_banner_$tag',
        pretendIos: true,
        home: const Scaffold(
          backgroundColor: BrandTokens.bg,
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: TrialEndingBanner(),
            ),
          ),
        ),
        user: trialUser,
      );
    });
  }
}
