import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/features/settings/settings_screen.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppProvider app;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'Coparentes',
      packageName: 'app.coparentes',
      version: '1.0.0',
      buildNumber: '1',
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
    app = AppProvider(
      authRepository: AuthRepository(
        apiClient: api,
        preferences: prefs,
        offlineStore: offline,
      ),
      consentRepository: ConsentRepository(apiClient: api),
      pinLockStore: PinLockStore(preferences: prefs),
      preferences: prefs,
    );
    // enterDemoRole clears isInitializing; avoid Duration.zero wait in testWidgets.
    await app.enterDemoRole(UserRole.parentA);
  });

  testWidgets('SettingsScreen opens on phone width without layout asserts',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(375, 812));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final exceptions = <Object>[];
    final old = FlutterError.onError;
    FlutterError.onError = (details) {
      exceptions.add(details.exception);
      old?.call(details);
    };
    addTearDown(() => FlutterError.onError = old);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Ustawienia'), findsWidgets);
    expect(find.text('Rodzina'), findsOneWidget);
    expect(find.byKey(const Key('settings_group_reports')), findsOneWidget);
    expect(find.text('Powiadomienia'), findsOneWidget);
    expect(find.text('Konto'), findsOneWidget);
    expect(find.text('Prywatność'), findsOneWidget);
    expect(find.text('Aplikacja'), findsOneWidget);
    expect(find.text('Wyloguj się'), findsOneWidget);
    // Extra Raporty row pushes footer off the first viewport — scroll to it.
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings_delete_account')),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings_delete_account')), findsOneWidget);

    final bad = exceptions.where((e) {
      final s = e.toString();
      return s.contains('Trailing widget') ||
          s.contains('ink splashes') ||
          s.contains('RenderBox was not laid out') ||
          s.contains('Null check operator') ||
          s.contains('A RenderFlex overflowed');
    }).toList();
    expect(bad, isEmpty, reason: bad.join('\n'));
  });
}
