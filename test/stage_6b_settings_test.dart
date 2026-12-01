import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/features/settings/sections/family_settings_section.dart';
import 'package:coparentes/features/settings/sections/notifications_settings_section.dart';
import 'package:coparentes/features/settings/settings_screen.dart';
import 'package:coparentes/features/settings/widgets/settings_square_switch.dart';
import 'package:coparentes/l10n/en_overlay.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _demoParentAId = 'user_demo_parent_a';

Future<AppProvider> _buildApp({
  Map<String, Object> prefsSeed = const {},
  WidgetTester? tester,
}) async {
  SharedPreferences.setMockInitialValues(Map<String, Object>.from(prefsSeed));
  PackageInfo.setMockInitialValues(
    appName: 'Coparentes',
    packageName: 'app.coparentes',
    version: '1.2.3',
    buildNumber: '9',
    buildSignature: '',
  );
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (call) async => null,
  );
  final prefs = await SharedPreferences.getInstance();
  final offline = OfflineStore(preferences: prefs);
  await offline.initialize();
  final api = AppApiClient(baseUrl: 'http://127.0.0.1:0/api');
  final app = AppProvider(
    authRepository: AuthRepository(
      apiClient: api,
      preferences: prefs,
      offlineStore: offline,
    ),
    consentRepository: ConsentRepository(apiClient: api),
    pinLockStore: PinLockStore(preferences: prefs),
    preferences: prefs,
  );
  if (tester != null) {
    for (var i = 0; i < 50 && app.isInitializing; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
  } else {
    for (var i = 0; i < 40 && app.isInitializing; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
  }
  await app.enterDemoRole(UserRole.parentA);
  return app;
}

Widget _wrap(AppProvider app, Widget home) {
  return ChangeNotifierProvider<AppProvider>.value(
    value: app,
    child: MaterialApp(home: home),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('notifyMessages survives provider reload', () async {
    final first = await _buildApp();
    expect(first.currentUser!.id, _demoParentAId);
    expect(first.notifyMessages, isTrue);

    await first.setNotifyMessages(false);
    expect(first.notifyMessages, isFalse);

    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getBool(AppProvider.notifyMessagesPrefsKey(_demoParentAId)),
      isFalse,
    );

    final second = await _buildApp(
      prefsSeed: {
        AppProvider.notifyMessagesPrefsKey(_demoParentAId): false,
      },
    );
    expect(second.currentUser!.id, _demoParentAId);
    expect(second.notifyMessages, isFalse);
  });

  testWidgets('SettingsFocus.parentInvite opens family and invite actions',
      (tester) async {
    final app = await _buildApp(tester: tester);
    await tester.pumpWidget(
      _wrap(app, const SettingsScreen(focus: SettingsFocus.parentInvite)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(FamilySettingsSection), findsOneWidget);
    expect(find.textContaining('Kod'), findsWidgets);
  });

  testWidgets('SettingsFocus.addChild expands add-child on family screen',
      (tester) async {
    final app = await _buildApp(tester: tester);
    await tester.pumpWidget(
      _wrap(app, const FamilySettingsSection(focus: SettingsFocus.addChild)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('add_child_tile')), findsOneWidget);
  });

  testWidgets('logout dialog appears', (tester) async {
    final app = await _buildApp(tester: tester);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_wrap(app, const SettingsScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final logout = find.byKey(const Key('settings_logout'));
    await tester.ensureVisible(logout);
    await tester.pump();
    await tester.tap(logout);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.text('Czy na pewno chcesz się wylogować z Coparentes?'),
      findsOneWidget,
    );
  });

  testWidgets('delete account still needs password sheet after confirm',
      (tester) async {
    final app = await _buildApp(tester: tester);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_wrap(app, const SettingsScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final delete = find.byKey(const Key('settings_delete_account'));
    await tester.ensureVisible(delete);
    await tester.pump();
    await tester.tap(delete);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Kontynuuj'), findsOneWidget);
    await tester.tap(find.text('Kontynuuj'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('hasło'), findsWidgets);
  });

  testWidgets('high-conflict switch calls provider', (tester) async {
    final app = await _buildApp(tester: tester);
    expect(app.highConflictMode, isFalse);

    await tester.pumpWidget(_wrap(app, const NotificationsSettingsSection()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(SettingsSquareSwitch), findsNWidgets(2));
    await tester.tap(find.byType(SettingsSquareSwitch).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(app.highConflictMode, isTrue);
  });

  test('English overlay covers new Stage 6b strings', () {
    for (final key in [
      'Ustawienia',
      'Imię, e-mail, hasło',
      'Zgody, Twoje dane, regulamin',
      'Język i kraj · pomoc',
      'Język i kraj',
      'Wiadomości włączone',
      'Wiadomości wyłączone',
      'tryb konfliktu włączony',
      'tryb konfliktu wyłączony',
      'Kod odzyskiwania',
      'Regulamin i polityka prywatności',
    ]) {
      expect(enOverlay.containsKey(key), isTrue, reason: key);
      expect(enOverlay[key], isNotEmpty);
    }
  });
}
