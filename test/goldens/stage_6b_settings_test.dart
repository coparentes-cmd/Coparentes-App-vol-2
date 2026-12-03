import 'dart:typed_data';

import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/features/settings/sections/account_settings_section.dart';
import 'package:coparentes/features/settings/sections/app_settings_section.dart';
import 'package:coparentes/features/settings/sections/family_settings_section.dart';
import 'package:coparentes/features/settings/sections/notifications_settings_section.dart';
import 'package:coparentes/features/settings/sections/privacy_settings_section.dart';
import 'package:coparentes/features/settings/settings_screen.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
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
  late AppProvider app;

  setUpAll(() {
    previousComparator = goldenFileComparator;
    final base = goldenFileComparator;
    if (base is LocalFileComparator) {
      goldenFileComparator = _TolerantGoldenComparator(
        Uri.parse('${base.basedir}/stage_6b_settings_test.dart'),
        maxDiffPercent: 0.06, // Linux CI font raster (jak stage_r2)
      );
    }
  });

  tearDownAll(() {
    goldenFileComparator = previousComparator;
  });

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
    // enterDemoRole clears isInitializing (avoid hanging Duration waits in setUp).
    await app.enterDemoRole(UserRole.parentA);
  });

  Future<void> pumpSettings(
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
      matchesGoldenFile('stage_6b/$name.png'),
    );
  }

  final variants = <(double, double, String)>[
    (360, 1.0, '360'),
    (390, 1.0, '390'),
    (430, 1.0, '430'),
    (390, 1.3, '390_ts13'),
    (390, 2.0, '390_ts20'),
  ];

  for (final (width, scale, tag) in variants) {
    testWidgets('settings main $tag', (tester) async {
      await pumpSettings(
        tester,
        width: width,
        textScale: scale,
        name: 'main_$tag',
        home: const SettingsScreen(),
      );
    });

    testWidgets('settings family $tag', (tester) async {
      await pumpSettings(
        tester,
        width: width,
        textScale: scale,
        name: 'family_$tag',
        home: const FamilySettingsSection(),
      );
    });

    testWidgets('settings notifications $tag', (tester) async {
      await pumpSettings(
        tester,
        width: width,
        textScale: scale,
        name: 'notifications_$tag',
        home: const NotificationsSettingsSection(),
      );
    });

    testWidgets('settings account $tag', (tester) async {
      await pumpSettings(
        tester,
        width: width,
        textScale: scale,
        name: 'account_$tag',
        home: const AccountSettingsSection(),
      );
    });

    testWidgets('settings privacy $tag', (tester) async {
      await pumpSettings(
        tester,
        width: width,
        textScale: scale,
        name: 'privacy_$tag',
        home: const PrivacySettingsSection(),
      );
    });

    testWidgets('settings app $tag', (tester) async {
      await pumpSettings(
        tester,
        width: width,
        textScale: scale,
        name: 'app_$tag',
        home: const AppSettingsSection(),
      );
    });
  }
}
