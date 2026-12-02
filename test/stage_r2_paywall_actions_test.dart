import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/screens/auth/paywall_screen.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Paint-only guard: paywall buttons still call the same AppProvider methods.
class _RecordingAppProvider extends AppProvider {
  _RecordingAppProvider({
    required super.authRepository,
    required super.consentRepository,
    required super.pinLockStore,
    required super.preferences,
  });

  AppUser? overrideUser;
  int checkoutCalls = 0;
  int portalCalls = 0;
  int logoutCalls = 0;

  @override
  AppUser? get currentUser => overrideUser;

  @override
  bool get isDemoMode => false;

  @override
  Future<String?> createCheckoutUrl() async {
    checkoutCalls += 1;
    return 'https://example.test/checkout';
  }

  @override
  Future<String?> createPortalUrl() async {
    portalCalls += 1;
    return 'https://example.test/portal';
  }

  @override
  void logout() {
    logoutCalls += 1;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingAppProvider app;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async => null,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async => true,
    );

    final prefs = await SharedPreferences.getInstance();
    final offline = OfflineStore(preferences: prefs);
    await offline.initialize();
    final api = AppApiClient(baseUrl: 'http://127.0.0.1:0/api');
    app = _RecordingAppProvider(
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
    app.overrideUser = AppUser(
      id: 'p1',
      name: 'Parent',
      email: 'p@example.com',
      role: UserRole.parentA,
      billingStatus: BillingStatus.expired,
      billingSource: 'stripe',
      createdAt: DateTime.utc(2026, 1, 1),
    );
  });

  Future<void> pumpPaywall(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          theme: AppTheme.buildLight(BrandTokens.action),
          home: const PaywallScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('Zamawiam i płacę calls createCheckoutUrl', (tester) async {
    await pumpPaywall(tester);
    await tester.tap(find.text('Zamawiam i płacę'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(app.checkoutCalls, 1);
    expect(app.portalCalls, 0);
  });

  testWidgets('Zarządzaj subskrypcją calls createPortalUrl', (tester) async {
    await pumpPaywall(tester);
    await tester.tap(find.text('Zarządzaj subskrypcją'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(app.portalCalls, 1);
    expect(app.checkoutCalls, 0);
  });

  testWidgets('Wyloguj calls logout', (tester) async {
    await pumpPaywall(tester);
    final logout = find.widgetWithText(TextButton, 'Wyloguj');
    await tester.ensureVisible(logout);
    await tester.pump();
    await tester.tap(logout);
    await tester.pump();
    expect(app.logoutCalls, 1);
  });
}
