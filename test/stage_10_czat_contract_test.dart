import 'package:coparentes/config/messaging_categories.dart';
import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/calendar_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/data/repositories/finance_repository.dart';
import 'package:coparentes/data/repositories/messaging_repository.dart';
import 'package:coparentes/features/messaging/messaging_screen.dart';
import 'package:coparentes/features/messaging/widgets/message_bubble.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:coparentes/utils/messaging_helpers.dart';
import 'package:coparentes/utils/swap_message_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _pl(DateTime d) {
  final day = d.day.toString().padLeft(2, '0');
  final month = d.month.toString().padLeft(2, '0');
  return '$day.$month.${d.year}';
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

  Future<
      ({
        AppProvider app,
        CalendarProvider calendar,
        MessagingProvider messaging,
        FinanceProvider finance,
      })> boot() async {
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
    return (
      app: app,
      calendar: calendar,
      messaging: messaging,
      finance: finance,
    );
  }

  testWidgets(
    'system swap message shows Akceptuj/Odrzuć for the other parent',
    (tester) async {
      final deps = await boot();
      await deps.app.enterDemoRole(UserRole.parentA);
      deps.calendar.initializeSampleData();
      deps.messaging.initializeSampleData();

      final swap = deps.calendar.swapRequests
          .firstWhere((item) => item.id == 'swap_001');
      final content = [
        swapRequestMessageHeader,
        '',
        'Oryginalny dzień: ${_pl(swap.originalDate)}',
        'Proponowany dzień: ${_pl(swap.proposedDate)}',
      ].join('\n');
      final message = Message(
        id: 'msg_swap',
        threadId: 'thread_demo_schedule',
        senderId: swap.requesterId,
        senderName: swap.requesterName,
        content: content,
        tone: MessageTone.neutral,
        attachments: const [],
        sentAt: swap.createdAt,
        isDelivered: true,
        isRead: true,
        hash: 'h',
        messageType: 'system',
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: deps.app),
            ChangeNotifierProvider.value(value: deps.calendar),
            ChangeNotifierProvider.value(value: deps.messaging),
            ChangeNotifierProvider.value(value: deps.finance),
          ],
          child: MaterialApp(
            locale: const Locale('pl'),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.buildLight(BrandTokens.action),
            home: Scaffold(
              body: MessageBubble(
                message: message,
                threadId: 'thread_demo_schedule',
                threadCategory: scheduleCategoryChannel,
                threadMessages: [message],
                isMe: false,
                group: const MessageGroupInfo(
                  isFirstInGroup: true,
                  isLastInGroup: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Akceptuj'), findsOneWidget);
      expect(find.text('Odrzuć'), findsOneWidget);
      expect(find.textContaining('Z KALENDARZA'), findsOneWidget);

      await tester.tap(find.text('Akceptuj'));
      await tester.pump();
      // Demo respond path should run without throwing.
      await tester.pump(const Duration(milliseconds: 50));
    },
  );

  testWidgets('MessagingScreen list shows Czat and unread count',
      (tester) async {
    final deps = await boot();
    await deps.app.enterDemoRole(UserRole.parentA);
    deps.messaging.initializeSampleData();
    deps.calendar.initializeSampleData();

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: deps.app),
            ChangeNotifierProvider.value(value: deps.calendar),
            ChangeNotifierProvider.value(value: deps.messaging),
            ChangeNotifierProvider.value(value: deps.finance),
          ],
          child: MaterialApp(
            locale: const Locale('pl'),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.buildLight(BrandTokens.action),
            home: const Scaffold(
              body: MessagingScreen(isTabActive: true),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Czat'), findsWidgets);
    expect(find.text('Nieprzeczytane'), findsOneWidget);
    expect(find.textContaining('Nowy wątek'), findsOneWidget);

    final unread = countUnreadMessagesForViewer(
      deps.messaging.threads,
      deps.app.currentUser!.id,
    );
    expect(unread, greaterThan(0));
  });

  testWidgets('openCategory filter opens Zmiana grafiku conversation chrome',
      (tester) async {
    final deps = await boot();
    await deps.app.enterDemoRole(UserRole.parentA);
    deps.messaging.initializeSampleData();
    deps.calendar.initializeSampleData();

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: deps.app),
            ChangeNotifierProvider.value(value: deps.calendar),
            ChangeNotifierProvider.value(value: deps.messaging),
            ChangeNotifierProvider.value(value: deps.finance),
          ],
          child: MaterialApp(
            locale: const Locale('pl'),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.buildLight(BrandTokens.action),
            home: const Scaffold(
              body: MessagingScreen(
                isTabActive: true,
                openCategory: scheduleCategoryChannel,
                openCategoryRequestId: 1,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Zmiana grafiku'), findsWidgets);
    expect(find.text('←'), findsOneWidget);
  });
}
