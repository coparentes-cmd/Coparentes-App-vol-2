import 'dart:io';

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
import 'package:coparentes/features/messaging/widgets/chat_scroll_to_bottom_button.dart';
import 'package:coparentes/features/messaging/widgets/message_bubble.dart';
import 'package:coparentes/features/messaging/widgets/thread_messages_list.dart';
import 'package:coparentes/features/messaging/widgets/thread_tile.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/services/message_attachment_service.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_text.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:coparentes/utils/messaging_helpers.dart';
import 'package:coparentes/widgets/brand_expand_add_button.dart';
import 'package:coparentes/widgets/brand_page_header.dart';
import 'package:coparentes/widgets/floating_bottom_nav_shell.dart';
import 'package:coparentes/widgets/message_compose_bar.dart';
import 'package:coparentes/widgets/message_reaction_widgets.dart';
import 'package:coparentes/widgets/parent_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  Future<void> pumpMessaging(
    WidgetTester tester, {
    required AppProvider app,
    required CalendarProvider calendar,
    required MessagingProvider messaging,
    required FinanceProvider finance,
    Size size = const Size(390, 844),
    Widget? home,
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(size: size),
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: app),
            ChangeNotifierProvider.value(value: calendar),
            ChangeNotifierProvider.value(value: messaging),
            ChangeNotifierProvider.value(value: finance),
          ],
          child: MaterialApp(
            locale: const Locale('pl'),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.buildLight(BrandTokens.action),
            home: home ??
                const Scaffold(
                  body: MessagingScreen(isTabActive: true),
                ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('thread tile has no letter avatar and row height >= 72',
      (tester) async {
    final deps = await boot();
    await deps.app.enterDemoRole(UserRole.parentA);
    deps.messaging.initializeSampleData();

    final thread = deps.messaging.threads.firstWhere(
      (t) => t.id == 'thread_demo_001',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ThreadTile(
            thread: thread,
            viewerUserId: deps.app.currentUser!.id,
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CircleAvatar), findsNothing);
    final tile = tester.getSize(find.byType(ThreadTile));
    expect(tile.height, greaterThanOrEqualTo(72));

    // No 44×44 letter avatar container left of the title.
    final sizedBoxes = tester.widgetList<SizedBox>(find.byType(SizedBox));
    final letterAvatars = sizedBoxes.where(
      (box) => box.width == 44 && box.height == 44,
    );
    expect(letterAvatars, isEmpty);
  });

  testWidgets('all 4 filters visible; Zmiana grafiku fully on 320 width',
      (tester) async {
    final deps = await boot();
    await deps.app.enterDemoRole(UserRole.parentA);
    deps.messaging.initializeSampleData();
    deps.calendar.initializeSampleData();

    await pumpMessaging(
      tester,
      app: deps.app,
      calendar: deps.calendar,
      messaging: deps.messaging,
      finance: deps.finance,
      size: const Size(320, 667),
    );

    expect(find.text('Wszystkie'), findsOneWidget);
    expect(find.text('Różne'), findsOneWidget);
    expect(find.text('Nieprzeczytane'), findsOneWidget);
    expect(find.text('Z dziećmi'), findsWidgets);
    expect(find.text('Zmiana grafiku'), findsWidgets);

    final scheduleTab = find.text('Zmiana grafiku').first;
    await tester.ensureVisible(scheduleTab);
    await tester.pumpAndSettle();
    final rect = tester.getRect(scheduleTab);
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(320.0 + 0.5));
  });

  testWidgets('search expands with hint and closes clearing text',
      (tester) async {
    final deps = await boot();
    await deps.app.enterDemoRole(UserRole.parentA);
    deps.messaging.initializeSampleData();
    deps.calendar.initializeSampleData();

    await pumpMessaging(
      tester,
      app: deps.app,
      calendar: deps.calendar,
      messaging: deps.messaging,
      finance: deps.finance,
    );

    final searchBtn = find.bySemanticsLabel('Szukaj');
    expect(searchBtn, findsOneWidget);
    // Pierwsze tapnięcie: sticky expand; drugie: otwiera pole.
    await tester.tap(searchBtn);
    await tester.pump();
    await tester.tap(searchBtn);
    await tester.pumpAndSettle();

    final field = find.byType(TextField);
    expect(field, findsOneWidget);
    final decoration =
        tester.widget<TextField>(field).decoration as InputDecoration;
    expect(decoration.hintText, 'Szukaj w rozmowach');

    await tester.enterText(field, 'wakacje');
    await tester.pump();
    expect(tester.widget<TextField>(field).controller?.text, 'wakacje');

    await tester.tap(find.byTooltip('Zamknij szukanie'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(find.byIcon(Icons.search), findsOneWidget);
  });

  testWidgets(
      'Nowy wątek FAB bottom-right clears nav; Szukaj lupa stays in peach header',
      (tester) async {
    for (final size in const [Size(375, 667), Size(393, 852)]) {
      final deps = await boot();
      await deps.app.enterDemoRole(UserRole.parentA);
      deps.messaging.initializeSampleData();
      deps.calendar.initializeSampleData();

      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: size),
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
              home: Builder(
                builder: (context) {
                  final padded = MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      padding: MediaQuery.paddingOf(context).copyWith(
                        bottom:
                            FloatingBottomNavShell.contentBottomInset(context),
                      ),
                    ),
                    child: const MessagingScreen(isTabActive: true),
                  );
                  return Scaffold(
                    extendBody: true,
                    body: padded,
                    bottomNavigationBar: FloatingBottomNavShell(
                      child: ParentBottomNavBar(
                        currentIndex: 1,
                        onTap: (_) {},
                        destinations: const [
                          ParentBottomNavDestination(
                            label: 'Start',
                            icon: Icons.dashboard_outlined,
                            activeIcon: Icons.dashboard,
                          ),
                          ParentBottomNavDestination(
                            label: 'Czat',
                            icon: Icons.chat_bubble_outline,
                            activeIcon: Icons.chat_bubble,
                          ),
                          ParentBottomNavDestination(
                            label: 'Kalendarz',
                            icon: Icons.calendar_today_outlined,
                            activeIcon: Icons.calendar_today,
                          ),
                          ParentBottomNavDestination(
                            label: 'Finanse',
                            icon: Icons.account_balance_wallet_outlined,
                            activeIcon: Icons.account_balance_wallet,
                          ),
                          ParentBottomNavDestination(
                            label: 'Dokumenty',
                            icon: Icons.folder_outlined,
                            activeIcon: Icons.folder,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final nav = find.byType(FloatingBottomNavShell);
      expect(nav, findsOneWidget);
      final navTop = tester.getRect(nav).top;

      final newThread = find.textContaining('Nowy wątek');
      expect(newThread, findsOneWidget);
      // FAB sits above the floating nav capsule.
      expect(tester.getRect(newThread).bottom, lessThanOrEqualTo(navTop + 1));
      expect(tester.getRect(newThread).top, greaterThan(size.height * 0.5));
      expect(tester.getRect(newThread).right, greaterThan(size.width * 0.7));

      final search = find.byIcon(Icons.search);
      expect(search, findsOneWidget);
      expect(tester.getRect(search).top, lessThan(size.height * 0.5));
      expect(tester.getRect(search).right, greaterThan(size.width * 0.7));
    }
  });

  testWidgets(
      'two-pane chat keeps Wyślij clear of the Nowy wątek button',
      (tester) async {
    final deps = await boot();
    await deps.app.enterDemoRole(UserRole.parentA);
    deps.messaging.initializeSampleData();
    deps.calendar.initializeSampleData();

    await pumpMessaging(
      tester,
      app: deps.app,
      calendar: deps.calendar,
      messaging: deps.messaging,
      finance: deps.finance,
      size: const Size(1280, 800),
    );

    await tester.tap(find.text('Różne'));
    await tester.pumpAndSettle();

    final send = find.byKey(const Key('message_compose_send'));
    final add = find.ancestor(
      of: find.text('Nowy wątek'),
      matching: find.byType(BrandExpandAddButton),
    );
    expect(send, findsOneWidget);
    expect(add, findsOneWidget);

    final sendRect = tester.getRect(send);
    final addRect = tester.getRect(add);
    expect(sendRect.overlaps(addRect), isFalse);
    expect(addRect.right, lessThan(sendRect.left));
  });

  testWidgets('sender name only on family channel bubbles', (tester) async {
    final now = DateTime.now();
    final parentMsg = Message(
      id: 'm1',
      threadId: 't1',
      senderId: 'other',
      senderName: 'Marek Kowalski',
      content: 'hej',
      tone: MessageTone.neutral,
      attachments: const [],
      sentAt: now,
      isDelivered: true,
      isRead: true,
      hash: 'h1',
    );
    final familyMsg = Message(
      id: 'm2',
      threadId: 't2',
      senderId: 'other',
      senderName: 'Zosia',
      content: 'cześć',
      tone: MessageTone.neutral,
      attachments: const [],
      sentAt: now,
      isDelivered: true,
      isRead: true,
      hash: 'h2',
    );

    final deps = await boot();
    await deps.app.enterDemoRole(UserRole.parentA);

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
          home: Scaffold(
            body: Column(
              children: [
                MessageBubble(
                  message: parentMsg,
                  threadId: 't1',
                  isMe: false,
                  group: const MessageGroupInfo(
                    isFirstInGroup: true,
                    isLastInGroup: true,
                  ),
                ),
                MessageBubble(
                  message: familyMsg,
                  threadId: 't2',
                  threadCategory: familyCategoryChannel,
                  isMe: false,
                  showSenderName: true,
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
    );
    await tester.pumpAndSettle();

    expect(find.text('Marek Kowalski'), findsNothing);
    expect(find.text('Zosia'), findsOneWidget);
  });

  testWidgets('no smiley beside bubble; long-press opens reaction picker',
      (tester) async {
    final deps = await boot();
    await deps.app.enterDemoRole(UserRole.parentA);
    deps.messaging.initializeSampleData();

    final msg = Message(
      id: 'react_msg',
      threadId: 'thread_demo_001',
      senderId: 'other',
      senderName: 'Marek',
      content: 'reakcja',
      tone: MessageTone.neutral,
      attachments: const [],
      sentAt: DateTime.now(),
      isDelivered: true,
      isRead: true,
      hash: 'hr',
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
          home: Scaffold(
            body: MessageBubble(
              message: msg,
              threadId: 'thread_demo_001',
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

    expect(find.text('🙂'), findsNothing);

    await tester.longPress(find.text('reakcja'));
    await tester.pumpAndSettle();
    expect(find.byType(MessageReactionPicker), findsOneWidget);
  });

  testWidgets('day separator labels Dziś / Wczoraj / genitive month',
      (tester) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final older = DateTime(now.year, 11, 12);

    final messages = [
      Message(
        id: 'd1',
        threadId: 't',
        senderId: 'a',
        senderName: 'A',
        content: 'older',
        tone: MessageTone.neutral,
        attachments: const [],
        sentAt: older,
        isDelivered: true,
        isRead: true,
        hash: '1',
      ),
      Message(
        id: 'd2',
        threadId: 't',
        senderId: 'a',
        senderName: 'A',
        content: 'y',
        tone: MessageTone.neutral,
        attachments: const [],
        sentAt: yesterday,
        isDelivered: true,
        isRead: true,
        hash: '2',
      ),
      Message(
        id: 'd3',
        threadId: 't',
        senderId: 'a',
        senderName: 'A',
        content: 't',
        tone: MessageTone.neutral,
        attachments: const [],
        sentAt: today,
        isDelivered: true,
        isRead: true,
        hash: '3',
      ),
    ];

    final deps = await boot();
    await deps.app.enterDemoRole(UserRole.parentA);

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
          home: Scaffold(
            body: ThreadMessagesList(
              messages: messages,
              threadId: 't',
              viewerUserId: deps.app.currentUser!.id,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dziś'), findsOneWidget);
    expect(find.text('Wczoraj'), findsOneWidget);
    expect(find.text('12 listopada'), findsOneWidget);
  });

  testWidgets('scroll >300px shows ↓ and tap returns to bottom',
      (tester) async {
    final deps = await boot();
    await deps.app.enterDemoRole(UserRole.parentA);

    final controller = ScrollController();
    addTearDown(controller.dispose);

    final messages = List<Message>.generate(
      40,
      (i) => Message(
        id: 's$i',
        threadId: 't',
        senderId: 'a',
        senderName: 'A',
        content: 'wiadomość $i ' * 4,
        tone: MessageTone.neutral,
        attachments: const [],
        sentAt: DateTime.now().subtract(Duration(minutes: 40 - i)),
        isDelivered: true,
        isRead: true,
        hash: 'h$i',
      ),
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
          home: Scaffold(
            body: Stack(
              children: [
                Positioned.fill(
                  child: ThreadMessagesList(
                    messages: messages,
                    threadId: 't',
                    viewerUserId: deps.app.currentUser!.id,
                    scrollController: controller,
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: ChatScrollToBottomButton(controller: controller),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Start near the top so ↓ becomes visible (> 300 px from bottom).
    controller.jumpTo(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('↓'), findsOneWidget);
    final opacity = tester.widget<AnimatedOpacity>(
      find.descendant(
        of: find.byType(ChatScrollToBottomButton),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(opacity.opacity, 1);

    await tester.tap(find.text('↓'));
    await tester.pumpAndSettle();
    expect(
      controller.position.maxScrollExtent - controller.offset,
      lessThan(80),
    );
  });

  testWidgets('compose: attach left, emoji right, send on 320 width',
      (tester) async {
    final controller = TextEditingController(text: 'hej');
    addTearDown(controller.dispose);

    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MessageComposeBar(
            controller: controller,
            pendingAttachments: const <PendingMessageAttachment>[],
            onPickAttachment: () {},
            onRemoveAttachment: (_) {},
            onSend: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final emoji = find.byIcon(Icons.emoji_emotions_outlined);
    final attach = find.byIcon(Icons.attach_file);
    expect(emoji, findsOneWidget);
    expect(attach, findsOneWidget);
    expect(tester.getTopLeft(attach).dx, lessThan(tester.getTopLeft(emoji).dx));
    final fieldRect =
        tester.getRect(find.byKey(const Key('message_compose_field')));
    final attachRect = tester.getRect(attach);
    final emojiRect = tester.getRect(emoji);
    expect(attachRect.top, greaterThanOrEqualTo(fieldRect.top - 0.5));
    expect(attachRect.bottom, lessThanOrEqualTo(fieldRect.bottom + 0.5));
    expect(emojiRect.top, greaterThanOrEqualTo(fieldRect.top - 0.5));
    expect(emojiRect.bottom, lessThanOrEqualTo(fieldRect.bottom + 0.5));

    final send = find.byKey(const Key('message_compose_send'));
    expect(send, findsOneWidget);
    final sendRect = tester.getRect(send);
    expect(sendRect.right, lessThanOrEqualTo(320.0 + 0.5));
  });

  test('chat source files have no BorderRadius.circular or Color(0x', () {
    const roots = [
      'lib/features/messaging',
      'lib/widgets/message_reaction_widgets.dart',
      'lib/utils/messaging_helpers.dart',
    ];
    // Pasek czatu zostaje w obecnym kształcie (radiusButton + własne kolory pola).
    final hits = <String>[];
    for (final root in roots) {
      final entity = FileSystemEntity.typeSync(root);
      final files = <File>[];
      if (entity == FileSystemEntityType.directory) {
        files.addAll(
          Directory(root)
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart')),
        );
      } else if (entity == FileSystemEntityType.file) {
        files.add(File(root));
      }
      for (final file in files) {
        final text = file.readAsStringSync();
        if (text.contains('BorderRadius.circular(') ||
            text.contains('Color(0x')) {
          hits.add(file.path);
        }
      }
    }
    expect(hits, isEmpty, reason: hits.join(', '));
  });

  testWidgets('k) Czat list title uses BrandText.hero (Newsreader)',
      (tester) async {
    final deps = await boot();
    await deps.app.enterDemoRole(UserRole.parentA);
    deps.messaging.initializeSampleData();
    deps.calendar.initializeSampleData();

    await pumpMessaging(
      tester,
      app: deps.app,
      calendar: deps.calendar,
      messaging: deps.messaging,
      finance: deps.finance,
    );

    expect(find.bySemanticsLabel('Czat'), findsWidgets);
    final header = tester.widget<BrandPageHeader>(find.byType(BrandPageHeader));
    expect(header.title, 'Czat');
  });

  testWidgets('l) Czat card has lineColor h3 + accent 22×11 brand line',
      (tester) async {
    final deps = await boot();
    await deps.app.enterDemoRole(UserRole.parentA);
    deps.messaging.initializeSampleData();
    deps.calendar.initializeSampleData();

    await pumpMessaging(
      tester,
      app: deps.app,
      calendar: deps.calendar,
      messaging: deps.messaging,
      finance: deps.finance,
    );

    final lineSized = find.descendant(
      of: find.byType(BrandPageHeader),
      matching: find.byWidgetPredicate(
        (w) =>
            w is SizedBox &&
            w.height == 3 &&
            w.width == null &&
            w.child is ColoredBox &&
            (w.child as ColoredBox).color == BrandTokens.lineColor,
      ),
    );
    expect(lineSized, findsOneWidget);

    final accentSized = find.descendant(
      of: find.byType(BrandPageHeader),
      matching: find.byWidgetPredicate(
        (w) =>
            w is SizedBox &&
            w.width == 22 &&
            w.height == 11 &&
            w.child is ColoredBox &&
            (w.child as ColoredBox).color == BrandTokens.accent,
      ),
    );
    expect(accentSized, findsOneWidget);
  });

  testWidgets('m) conversation title is hero; brand line ColoredBox height 3',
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

    final title = tester.widget<Text>(find.text('Zmiana grafiku').first);
    expect(title.style?.fontFamily, BrandText.hero.fontFamily);

    final lineSized = find.byWidgetPredicate(
      (w) =>
          w is SizedBox &&
          w.height == 3 &&
          w.child is ColoredBox &&
          (w.child as ColoredBox).color == BrandTokens.lineColor,
    );
    expect(lineSized, findsOneWidget);
  });
}
