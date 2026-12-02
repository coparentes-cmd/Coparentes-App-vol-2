import 'dart:typed_data';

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
import 'package:coparentes/theme/brand_text.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:coparentes/utils/messaging_helpers.dart';
import 'package:coparentes/utils/swap_message_utils.dart';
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

String _pl(DateTime d) {
  final day = d.day.toString().padLeft(2, '0');
  final month = d.month.toString().padLeft(2, '0');
  return '$day.$month.${d.year}';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GoldenFileComparator previousComparator;

  setUpAll(() async {
    previousComparator = goldenFileComparator;
    final base = goldenFileComparator;
    if (base is LocalFileComparator) {
      goldenFileComparator = _TolerantGoldenComparator(
        Uri.parse('${base.basedir}/stage_10_czat_test.dart'),
        // Linux CI font AA ~3–5% vs macOS goldens (same as stage_r2).
        maxDiffPercent: 0.06,
      );
    }
    // Brand faces used by BrandText (Hanken / Newsreader).
    final hanken = FontLoader(BrandText.sans)
      ..addFont(rootBundle.load('assets/fonts/HankenGrotesk[wght].ttf'));
    await hanken.load();
    final newsreader = FontLoader(BrandText.serif)
      ..addFont(rootBundle.load('assets/fonts/Newsreader[opsz,wght].ttf'));
    await newsreader.load();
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
    await app.enterDemoRole(UserRole.parentA);
    calendar.initializeSampleData();
    messaging.initializeSampleData();
    return (
      app: app,
      calendar: calendar,
      messaging: messaging,
      finance: finance,
    );
  }

  Future<void> pumpWrapped(
    WidgetTester tester, {
    required Widget home,
    required double width,
    required double textScale,
  }) async {
    await tester.binding.setSurfaceSize(Size(width, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final deps = await boot();
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: Size(width, 844),
          textScaler: TextScaler.linear(textScale),
        ),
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
            home: Scaffold(body: home),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final width in [360.0, 390.0, 430.0]) {
    for (final scale in [1.3, 2.0]) {
      final tag = '${width.toInt()}_t${scale.toString().replaceAll('.', '')}';

      testWidgets('czat list $tag', (tester) async {
        await pumpWrapped(
          tester,
          width: width,
          textScale: scale,
          home: const MessagingScreen(isTabActive: true),
        );
        await expectLater(
          find.byType(MessagingScreen),
          matchesGoldenFile('goldens/stage_10_czat_list_$tag.png'),
        );
      });

      testWidgets('czat schedule pending+old swap $tag', (tester) async {
        await tester.binding.setSurfaceSize(Size(width, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final deps = await boot();
        final pending = deps.calendar.swapRequests
            .firstWhere((item) => item.id == 'swap_001');
        final accepted = deps.calendar.swapRequests
            .firstWhere((item) => item.id == 'swap_002');

        final pendingMsg = Message(
          id: 'msg_pending',
          threadId: 't',
          senderId: pending.requesterId,
          senderName: pending.requesterName,
          content: [
            swapRequestMessageHeader,
            '',
            'Oryginalny dzień: ${_pl(pending.originalDate)}',
            'Proponowany dzień: ${_pl(pending.proposedDate)}',
          ].join('\n'),
          tone: MessageTone.neutral,
          attachments: const [],
          sentAt: pending.createdAt,
          hash: 'hp',
          messageType: 'system',
        );
        final oldMsg = Message(
          id: 'msg_old',
          threadId: 't',
          senderId: accepted.requesterId,
          senderName: accepted.requesterName,
          content: [
            swapRequestMessageHeader,
            '',
            'Oryginalny dzień: ${_pl(accepted.originalDate)}',
            'Proponowany dzień: ${_pl(accepted.proposedDate)}',
          ].join('\n'),
          tone: MessageTone.neutral,
          attachments: const [],
          sentAt: accepted.createdAt,
          hash: 'ho',
          messageType: 'system',
        );

        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: Size(width, 844),
              textScaler: TextScaler.linear(scale),
            ),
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
                home: Scaffold(
                  body: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      const Text('Zmiana grafiku'),
                      MessageBubble(
                        message: oldMsg,
                        threadId: 't',
                        threadCategory: scheduleCategoryChannel,
                        threadMessages: [oldMsg, pendingMsg],
                        isMe: false,
                        group: const MessageGroupInfo(
                          isFirstInGroup: true,
                          isLastInGroup: true,
                        ),
                      ),
                      MessageBubble(
                        message: pendingMsg,
                        threadId: 't',
                        threadCategory: scheduleCategoryChannel,
                        threadMessages: [oldMsg, pendingMsg],
                        isMe: false,
                        group: const MessageGroupInfo(
                          isFirstInGroup: true,
                          isLastInGroup: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/stage_10_czat_schedule_$tag.png'),
        );
      });
    }
  }
}
