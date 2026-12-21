import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/ai_assistant_repository.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/features/messaging/ai_assist_flow.dart';
import 'package:coparentes/features/messaging/widgets/ai_assist_sheet.dart';
import 'package:coparentes/features/settings/sections/ai_assistant_settings_section.dart';
import 'package:coparentes/features/settings/settings_screen.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/services/message_attachment_service.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:coparentes/features/messaging/widgets/chat_ai_assist_button.dart';
import 'package:coparentes/widgets/message_compose_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAiAssistantRepository extends AiAssistantRepository {
  _FakeAiAssistantRepository()
      : super(apiClient: AppApiClient(baseUrl: 'http://127.0.0.1:0/api'));

  bool enabled = false;
  bool failRewrite = false;
  String suggestion = 'Czy możemy ustalić odbiór o 16?';
  int setCalls = 0;

  @override
  Future<AiAssistantState> fetchState() async {
    return AiAssistantState(available: true, enabled: enabled);
  }

  @override
  Future<AiAssistantState> setEnabled(bool granted) async {
    setCalls += 1;
    enabled = granted;
    return AiAssistantState(
      available: true,
      enabled: granted,
      grantedAt: DateTime.now(),
      revokedAt: granted ? null : DateTime.now(),
    );
  }

  @override
  Future<String> rewrite(String text) async {
    if (failRewrite) {
      throw const ApiException(503, 'ai_unavailable');
    }
    return suggestion;
  }
}

Future<AppProvider> _buildApp({
  required _FakeAiAssistantRepository repo,
  WidgetTester? tester,
}) async {
  SharedPreferences.setMockInitialValues({});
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
    aiAssistantRepository: repo,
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
  return app;
}

AppUser _parent() {
  return AppUser(
    id: 'parent-ai',
    name: 'Rodzic',
    email: 'rodzic@example.com',
    role: UserRole.parentA,
    createdAt: DateTime(2026, 1, 1),
  );
}

Widget _wrap(AppProvider app, Widget home) {
  return ChangeNotifierProvider<AppProvider>.value(
    value: app,
    child: MaterialApp(home: home),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AI button hidden unless showAiAssist', (tester) async {
    final controller = TextEditingController(text: 'Oddaj dziecko');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _chatWithAi(
            controller: controller,
            showAiAssist: false,
            onAiAssist: () {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('message_compose_ai')), findsNothing);
  });

  testWidgets('AI button stays disabled until there is draft text',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _chatWithAi(
            controller: controller,
            showAiAssist: true,
            onAiAssist: () => tapped += 1,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('message_compose_ai')), findsOneWidget);
    final aiRect = tester.getRect(find.byKey(const Key('message_compose_ai')));
    final fieldRect =
        tester.getRect(find.byKey(const Key('message_compose_field')));
    expect(aiRect.height, BrandTokens.tap);
    expect(aiRect.width, greaterThanOrEqualTo(BrandTokens.tap));
    expect(
      fieldRect.top - aiRect.bottom,
      greaterThanOrEqualTo(ChatAiAssistButton.bottomInset - 0.5),
    );
    expect(aiRect.right, greaterThan(fieldRect.center.dx));
    final aiIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(const Key('message_compose_ai')),
        matching: find.byType(Icon),
      ),
    );
    expect(aiIcon.size, 26);
    expect(aiIcon.color, BrandTokens.actionFg);
    await tester.tap(find.byKey(const Key('message_compose_ai')));
    await tester.pump();
    expect(tapped, 0);
    await tester.tap(find.byKey(const Key('message_compose_ai')));
    await tester.pump();
    expect(tapped, 0);

    controller.text = 'Możemy przesunąć odbiór?';
    await tester.pump();
    await tester.tap(find.byKey(const Key('message_compose_ai')));
    await tester.pump();
    expect(tapped, 0);
    await tester.tap(find.byKey(const Key('message_compose_ai')));
    await tester.pump();
    expect(tapped, 1);
  });

  testWidgets('demo settings hide Asystent AI', (tester) async {
    final repo = _FakeAiAssistantRepository();
    final app = await _buildApp(repo: repo, tester: tester);
    await app.enterDemoRole(UserRole.parentA);
    await tester.pumpWidget(_wrap(app, const SettingsScreen()));
    await tester.pump();
    expect(find.byKey(const Key('settings_group_ai')), findsNothing);
  });

  testWidgets('consent cancel keeps assistant off', (tester) async {
    final repo = _FakeAiAssistantRepository();
    final app = await _buildApp(repo: repo, tester: tester);
    app.configureParentTestSession(
      parentUser: _parent(),
      aiFeatureAvailable: true,
    );
    await tester.pumpWidget(_wrap(app, const AiAssistantSettingsSection()));
    await tester.pump();

    await tester.tap(find.byKey(const Key('ai_assistant_switch')));
    await tester.pump();
    expect(find.textContaining('Anthropic'), findsOneWidget);

    await tester.tap(find.byKey(const Key('ai_consent_cancel')));
    await tester.pump();
    expect(repo.setCalls, 0);
    expect(app.aiAssistantEnabled, isFalse);
  });

  testWidgets('consent agree turns assistant on', (tester) async {
    final repo = _FakeAiAssistantRepository();
    final app = await _buildApp(repo: repo, tester: tester);
    app.configureParentTestSession(
      parentUser: _parent(),
      aiFeatureAvailable: true,
    );
    await tester.pumpWidget(_wrap(app, const AiAssistantSettingsSection()));
    await tester.pump();

    await tester.tap(find.byKey(const Key('ai_assistant_switch')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('ai_consent_agree')));
    await tester.pump();
    await tester.pump();
    expect(repo.setCalls, 1);
    expect(app.aiAssistantEnabled, isTrue);
  });

  testWidgets('Użyj inserts suggestion and does not send', (tester) async {
    final repo = _FakeAiAssistantRepository()..enabled = true;
    final app = await _buildApp(repo: repo, tester: tester);
    app.configureParentTestSession(
      parentUser: _parent(),
      aiFeatureAvailable: true,
      aiEnabled: true,
    );
    final controller = TextEditingController(text: 'Oddaj dziecko natychmiast');
    addTearDown(controller.dispose);
    var sent = 0;

    await tester.pumpWidget(
      _wrap(
        app,
        Scaffold(
          body: Builder(
            builder: (context) {
              return _chatWithAi(
                controller: controller,
                showAiAssist: app.aiAssistantAvailable,
                onSend: () => sent += 1,
                onAiAssist: () => runAiAssistFlow(
                  context: context,
                  app: app,
                  controller: controller,
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('message_compose_ai')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('message_compose_ai')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(AlertDialog), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text(repo.suggestion), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('ai_assist_use')));
    await tester.tap(find.byKey(const Key('ai_assist_use')));
    await tester.pumpAndSettle();
    expect(controller.text, repo.suggestion);
    expect(sent, 0);
  });

  testWidgets('Ignoruj leaves the original draft', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return TextButton(
              onPressed: () {
                showAiAssistSheet(
                  context: context,
                  original: 'Oryginał',
                  suggestion: 'Nowa wersja',
                );
              },
              child: const Text('open'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Nowa wersja'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('ai_assist_ignore')));
    await tester.tap(find.byKey(const Key('ai_assist_ignore')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Nowa wersja'), findsNothing);
  });

  testWidgets('rewrite error shows unavailable and keeps draft',
      (tester) async {
    final repo = _FakeAiAssistantRepository()
      ..enabled = true
      ..failRewrite = true;
    final app = await _buildApp(repo: repo, tester: tester);
    app.configureParentTestSession(
      parentUser: _parent(),
      aiFeatureAvailable: true,
      aiEnabled: true,
    );
    final controller = TextEditingController(text: 'Oddaj dziecko');
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _wrap(
        app,
        Scaffold(
          body: Builder(
            builder: (context) {
              return _chatWithAi(
                controller: controller,
                showAiAssist: true,
                onAiAssist: () => runAiAssistFlow(
                  context: context,
                  app: app,
                  controller: controller,
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('message_compose_ai')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('message_compose_ai')));
    await tester.pump();
    await tester.pump();
    expect(find.text('Asystent jest teraz niedostępny'), findsOneWidget);
    expect(controller.text, 'Oddaj dziecko');
  });
}

Widget _chatWithAi({
  required TextEditingController controller,
  required bool showAiAssist,
  required VoidCallback onAiAssist,
  VoidCallback? onSend,
}) {
  return _ChatAiHarness(
    controller: controller,
    showAiAssist: showAiAssist,
    onAiAssist: onAiAssist,
    onSend: onSend,
  );
}

class _ChatAiHarness extends StatefulWidget {
  final TextEditingController controller;
  final bool showAiAssist;
  final VoidCallback onAiAssist;
  final VoidCallback? onSend;

  const _ChatAiHarness({
    required this.controller,
    required this.showAiAssist,
    required this.onAiAssist,
    this.onSend,
  });

  @override
  State<_ChatAiHarness> createState() => _ChatAiHarnessState();
}

class _ChatAiHarnessState extends State<_ChatAiHarness> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onDraftChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onDraftChanged);
    super.dispose();
  }

  void _onDraftChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              const SizedBox.expand(),
              if (widget.showAiAssist)
                Positioned(
                  right: ChatAiAssistButton.rightInset,
                  bottom: ChatAiAssistButton.bottomInset,
                  child: ChatAiAssistButton(
                    enabled: widget.controller.text.trim().isNotEmpty,
                    onPressed: widget.onAiAssist,
                  ),
                ),
            ],
          ),
        ),
        MessageComposeBar(
          controller: widget.controller,
          pendingAttachments: const <PendingMessageAttachment>[],
          onPickAttachment: () {},
          onRemoveAttachment: (_) {},
          onSend: widget.onSend ?? () {},
        ),
      ],
    );
  }
}
