import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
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
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppProvider appProvider;
  late OfflineSyncProvider offlineSync;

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
      messagingRepository:
          MessagingRepository(apiClient: api, offlineStore: offline),
      exportRepository: ExportRepository(apiClient: api, offlineStore: offline),
      calendarRepository:
          CalendarRepository(apiClient: api, offlineStore: offline),
      financeRepository: FinanceRepository(apiClient: api, offlineStore: offline),
      documentsRepository:
          DocumentsRepository(apiClient: api, offlineStore: offline),
      offlineStore: offline,
    );
    for (var i = 0; i < 50 && appProvider.isInitializing; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
  });

  testWidgets('wide login feature copy stays readable on the light background',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppProvider>.value(value: appProvider),
          ChangeNotifierProvider<OfflineSyncProvider>.value(value: offlineSync),
        ],
        child: MaterialApp(
          theme: AppTheme.buildLight(BrandTokens.action),
          home: const RoleSelectionScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    for (final title in ['Komunikacja', 'Organizacja', 'Finanse']) {
      final text = tester.widget<Text>(find.text(title));
      expect(text.style?.color, BrandTokens.ink);
    }

    final subtitle = tester.widget<Text>(
      find.text('Wiadomości i archiwizacja rozmów w jednym miejscu.'),
    );
    expect(subtitle.style?.color, BrandTokens.muted);
  });
}
