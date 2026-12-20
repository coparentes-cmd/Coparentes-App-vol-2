import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/data/repositories/messaging_repository.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/providers/messaging_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingMessagingRepository extends MessagingRepository {
  _RecordingMessagingRepository({
    required super.apiClient,
    required super.offlineStore,
  });

  int markReadCalls = 0;

  @override
  Future<MessageThread?> markThreadRead(String threadId) async {
    markReadCalls += 1;
    return null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async => null,
    );
  });

  test('local markThreadRead clears unread without calling the API', () async {
    final preferences = await SharedPreferences.getInstance();
    final api = AppApiClient(baseUrl: 'http://127.0.0.1:0/api');
    final repo = _RecordingMessagingRepository(
      apiClient: api,
      offlineStore: OfflineStore(preferences: preferences),
    );
    final messaging = MessagingProvider(repository: repo);
    messaging.initializeSampleData();
    final thread = messaging.threads.firstWhere((item) => item.hasUnread);

    await messaging.markThreadRead(
      thread.id,
      viewerUserId: 'user_demo_parent_a',
      localOnly: true,
    );

    expect(repo.markReadCalls, 0);
    expect(messaging.getThreadById(thread.id)?.hasUnread, isFalse);
  });

  test('expired session does not leave demo mode', () async {
    final preferences = await SharedPreferences.getInstance();
    final api = AppApiClient(baseUrl: 'http://127.0.0.1:0/api');
    final offline = OfflineStore(preferences: preferences);
    final app = AppProvider(
      authRepository: AuthRepository(
        apiClient: api,
        preferences: preferences,
        offlineStore: offline,
      ),
      consentRepository: ConsentRepository(apiClient: api),
      pinLockStore: PinLockStore(preferences: preferences),
      preferences: preferences,
    );
    await app.enterDemoRole(UserRole.parentA);
    expect(app.isDemoMode, isTrue);

    app.handleExpiredSession();

    expect(app.isDemoMode, isTrue);
    expect(app.currentUser, isNotNull);
  });
}
