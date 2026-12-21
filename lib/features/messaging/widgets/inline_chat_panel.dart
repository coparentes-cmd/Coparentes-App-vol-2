import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/messaging_categories.dart';
import '../../../models/models.dart';
import '../../../providers/app_provider.dart';
import '../../../providers/calendar_provider.dart';
import '../../../providers/messaging_provider.dart';
import '../../../providers/offline_sync_provider.dart';
import '../../../services/message_attachment_service.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/brand_tokens.dart';
import '../../../utils/message_tag_search.dart';
import '../../../utils/messaging_helpers.dart';
import '../../../utils/swap_message_utils.dart';
import '../../../widgets/message_compose_bar.dart';
import '../../../widgets/message_send_countdown_bar.dart';
import '../ai_assist_flow.dart';
import '../chat_follow_scroll.dart';
import 'chat_ai_assist_button.dart';
import 'e2e_chat_gate.dart';
import 'thread_messages_list.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';

class InlineCategoryChatPanel extends StatefulWidget {
  final String? category;
  final String? threadId;
  final bool allowPrivateTags;
  final MessageSearchQuery? messageSearchQuery;

  const InlineCategoryChatPanel({
    super.key,
    this.category,
    this.threadId,
    this.allowPrivateTags = false,
    this.messageSearchQuery,
  }) : assert(
          (category != null) ^ (threadId != null),
          'Provide either category or threadId',
        );

  @override
  State<InlineCategoryChatPanel> createState() =>
      InlineCategoryChatPanelState();
}

class InlineCategoryChatPanelState extends State<InlineCategoryChatPanel> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final ChatFollowScroll _followScroll =
      ChatFollowScroll(_scrollController);
  Timer? _livePollTimer;
  Timer? _hcCountdownTimer;
  int _hcSecondsRemaining = 0;
  String? _threadId;
  bool _initializing = true;
  bool _e2eBlocked = false;
  bool _sending = false;
  final List<PendingMessageAttachment> _pendingAttachments = [];

  bool get _hcCountdownActive => _hcCountdownTimer != null;

  Future<void> _pickAttachment() async {
    if (_pendingAttachments.length >= maxMessageAttachmentsPerMessage) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Możesz dodać maksymalnie 3 załączniki.')),
        ),
      );
      return;
    }

    try {
      final picked = await MessageAttachmentPicker.pickAttachment();
      if (!mounted || picked == null) {
        return;
      }
      setState(() => _pendingAttachments.add(picked));
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  void _removeAttachment(String attachmentId) {
    setState(
      () => _pendingAttachments.removeWhere((item) => item.id == attachmentId),
    );
  }

  @override
  void initState() {
    super.initState();
    _followScroll.attach();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_ensureThread());
    });
  }

  void _startLivePollIfNeeded() {
    if (_livePollTimer != null || !mounted) {
      return;
    }
    if (context.read<AppProvider>().isDemoMode) {
      return;
    }
    _livePollTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _pollMessages(),
    );
  }

  @override
  void dispose() {
    _livePollTimer?.cancel();
    _hcCountdownTimer?.cancel();
    _followScroll.detach();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _ensureThread() async {
    if (!mounted) {
      return;
    }
    final appProvider = context.read<AppProvider>();

    if (!appProvider.isDemoMode) {
      final unlocked = await ensureE2eUnlockedForChat(context);
      if (!mounted) {
        return;
      }
      if (!unlocked) {
        setState(() {
          _e2eBlocked = true;
          _initializing = false;
        });
        return;
      }
      setState(() => _e2eBlocked = false);
    }

    if (!mounted) {
      return;
    }

    final messagingFresh = context.read<MessagingProvider>();
    final appFresh = context.read<AppProvider>();

    if (!appFresh.isDemoMode && messagingFresh.threads.isEmpty) {
      await messagingFresh.loadThreads(
        viewerUserId: appFresh.currentUser?.id,
        notifyEnabled: false,
      );
    }

    if (!mounted) {
      return;
    }

    MessageThread? thread;
    if (widget.threadId != null) {
      thread = messagingFresh.getThreadById(widget.threadId!);
    } else if (appFresh.isDemoMode) {
      thread = messagingFresh.getCategoryChannel(widget.category!);
      // Demo seed can land after this panel mounts; wait briefly for hydrate.
      if (thread == null) {
        for (var attempt = 0; attempt < 8 && mounted; attempt++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          if (!mounted) {
            return;
          }
          thread = context
              .read<MessagingProvider>()
              .getCategoryChannel(widget.category!);
          if (thread != null) {
            break;
          }
        }
      }
    } else {
      thread = await messagingFresh.openCategoryChannel(
        widget.category!,
        parentUserIds: appFresh.parentMemberIds,
        childUserIds: appFresh.childMemberIds,
      );
    }

    if (!mounted) {
      return;
    }

    if (thread == null) {
      setState(() => _initializing = false);
      return;
    }

    final userId = context.read<AppProvider>().currentUser?.id;
    _threadId = thread.id;
    if (userId != null && !appFresh.isDemoMode) {
      await messagingFresh.markThreadRead(thread.id, viewerUserId: userId);
    }

    final category = widget.category ?? thread.category;
    if (isSwapScheduleThread(category)) {
      unawaited(context.read<CalendarProvider>().load(silent: true));
    }

    setState(() => _initializing = false);
    _followScroll.followLatest(animate: false);
    if (!appFresh.isDemoMode) {
      context.read<OfflineSyncProvider>().pollMessagingNow();
    }
    // Gate OK + wątek gotowy — dopiero wtedy live poll (jak ThreadScreen).
    _startLivePollIfNeeded();
  }

  void _pollMessages() {
    if (!mounted) {
      return;
    }
    final appProvider = context.read<AppProvider>();
    if (appProvider.isDemoMode) {
      return;
    }
    final messaging = context.read<MessagingProvider>();
    messaging
        .loadThreads(
      viewerUserId: appProvider.currentUser?.id,
      notifyEnabled: false,
      silent: true,
    )
        .then((_) {
      if (!mounted || widget.category == null) {
        return;
      }
      final current = messaging.getCategoryChannel(widget.category!);
      if (current != null &&
          current.id != _threadId &&
          !current.id.startsWith('local_')) {
        setState(() => _threadId = current.id);
      }
    });
  }

  Future<String?> _resolveActiveThreadId(MessagingProvider messaging) async {
    if (widget.threadId != null) {
      return widget.threadId;
    }
    if (widget.category == null) {
      return _threadId;
    }

    final isDemo = context.read<AppProvider>().isDemoMode;
    if (isDemo) {
      final thread = messaging.getCategoryChannel(widget.category!);
      if (thread != null) {
        _threadId = thread.id;
        return thread.id;
      }
      return null;
    }

    final thread = await messaging.openCategoryChannel(
      widget.category!,
      parentUserIds: context.read<AppProvider>().parentMemberIds,
      childUserIds: context.read<AppProvider>().childMemberIds,
    );
    if (thread != null) {
      _threadId = thread.id;
      return thread.id;
    }
    return null;
  }

  Future<void> _handleSendTap() async {
    final content = _controller.text.trim();
    if ((content.isEmpty && _pendingAttachments.isEmpty) || _sending) {
      return;
    }
    if (_hcCountdownActive) {
      return;
    }

    final app = context.read<AppProvider>();
    if (!(app.highConflictMode && !app.isDemoMode)) {
      await _performSend();
      return;
    }

    setState(() => _hcSecondsRemaining = 5);
    _hcCountdownTimer?.cancel();
    _hcCountdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_hcSecondsRemaining <= 1) {
        timer.cancel();
        _hcCountdownTimer = null;
        setState(() => _hcSecondsRemaining = 0);
        unawaited(_performSend());
        return;
      }
      setState(() => _hcSecondsRemaining -= 1);
    });
    setState(() {});
  }

  void _cancelHcCountdown() {
    _hcCountdownTimer?.cancel();
    _hcCountdownTimer = null;
    if (!mounted) {
      return;
    }
    setState(() => _hcSecondsRemaining = 0);
  }

  Future<void> _performSend() async {
    final content = _controller.text.trim();
    if ((content.isEmpty && _pendingAttachments.isEmpty) || _sending) {
      return;
    }

    final messaging = context.read<MessagingProvider>();
    final appProvider = context.read<AppProvider>();
    final threadId = await _resolveActiveThreadId(messaging);
    if (threadId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showTopSnackBar(
          SnackBar(
              content: Text(context.tr('Nie udało się otworzyć rozmowy.'))),
        );
      }
      return;
    }

    setState(() => _sending = true);
    final attachments =
        _pendingAttachments.map((item) => item.toApiPayload()).toList();
    final sent = await messaging.sendMessage(
      threadId: threadId,
      channelCategory: widget.category,
      content: content,
      tone: MessageTone.neutral,
      attachments: attachments,
      localOnly: appProvider.isDemoMode,
      demoSender: appProvider.currentUser,
      parentUserIds: appProvider.parentMemberIds,
    );
    if (!mounted) {
      return;
    }

    setState(() {
      _sending = false;
      if (sent != null) {
        _threadId = sent.id;
        _controller.clear();
        _pendingAttachments.clear();
      }
    });
    if (sent == null) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            messaging.error ?? context.tr('Nie udało się wysłać wiadomości.'),
          ),
        ),
      );
    }
    _followScroll.followLatest();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final user = app.currentUser;
    final isReadOnly = user?.role == UserRole.observer;
    final childPanelChrome = user?.role == UserRole.child;
    final showAiAssist = !childPanelChrome && app.aiAssistantAvailable;
    final messaging = context.watch<MessagingProvider>();
    final thread =
        _threadId == null ? null : messaging.getThreadById(_threadId!);

    // Recover if demo hydrate finished after the first failed resolve.
    if (!_initializing &&
        thread == null &&
        widget.category != null &&
        context.read<AppProvider>().isDemoMode) {
      final recovered = messaging.getCategoryChannel(widget.category!);
      if (recovered != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _threadId != null) {
            return;
          }
          setState(() => _threadId = recovered.id);
        });
      }
    }

    if (_initializing) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_e2eBlocked) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.tr('Podaj hasło, aby odblokować wiadomości'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _e2eBlocked = false;
                    _initializing = true;
                  });
                  unawaited(_ensureThread());
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BrandTokens.buttonBorderRadius,
                  ),
                ),
                child: Text(context.tr('Odblokuj')),
              ),
            ],
          ),
        ),
      );
    }

    if (thread == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            widget.threadId != null
                ? context.tr('Nie znaleziono wątku.')
                : context
                    .tr('Nie udało się otworzyć rozmowy „{category}”.')
                    .replaceAll('{category}', widget.category ?? ''),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    final panelCategory = widget.category ?? thread.category;
    final isChildViewer =
        context.watch<AppProvider>().currentUser?.role == UserRole.child;
    final panelSubtitle = widget.threadId != null
        ? context.tr(threadListTitle(thread))
        : context.tr(categoryChannelSubtitle(panelCategory));
    final visibleMessages = widget.messageSearchQuery == null
        ? thread.messages
        : filterMessagesForSearch(
            messages: thread.messages,
            query: widget.messageSearchQuery!,
            tagsByMessageId: messaging.tagsByMessageId,
          );
    final hasSearchFilter = widget.messageSearchQuery != null &&
        !widget.messageSearchQuery!.isEmpty;
    if (!hasSearchFilter) {
      _followScroll.syncMessages(
        count: thread.messages.length,
        lastMessageId: thread.messages.isEmpty ? null : thread.messages.last.id,
      );
    }
    // Child chrome already has the Czat title — hide channel subtitle there.
    final showPanelSubtitle = widget.threadId == null && !isChildViewer;

    return Column(
      children: [
        if (showPanelSubtitle)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              panelSubtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        Expanded(
          child: ColoredBox(
            color: imessageChatBackground,
            child: Stack(
              children: [
                Positioned.fill(
                  child: thread.messages.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  thread.categoryIcon,
                                  size: 48,
                                  color: thread.categoryColor
                                      .withValues(alpha: 0.5),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  panelCategory == allTabLabel
                                      ? context.tr('Brak wiadomości')
                                      : widget.threadId != null
                                          ? context
                                              .tr('Brak wiadomości w tym wątku')
                                          : context
                                              .tr(
                                                  'Brak wiadomości w „{category}”')
                                              .replaceAll(
                                                  '{category}', panelCategory),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  context
                                      .tr('Napisz pierwszą wiadomość poniżej'),
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : visibleMessages.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.search_off,
                                      size: 48,
                                      color: AppTheme.textHint
                                          .withValues(alpha: 0.7),
                                    ),
                                    SizedBox(height: 12),
                                    Text(
                                      context.tr('Brak wyników'),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      hasSearchFilter
                                          ? context.tr(
                                              'Spróbuj innej frazy lub tagu, np. tag:paragon')
                                          : context.tr(
                                              'Brak wiadomości do wyświetlenia'),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Stack(
                              children: [
                                Positioned.fill(
                                  child: ThreadMessagesList(
                                    messages: visibleMessages,
                                    threadId: thread.id,
                                    threadCategory: panelCategory,
                                    viewerUserId: user?.id,
                                    allowPrivateTags: widget.allowPrivateTags,
                                    scrollController: _scrollController,
                                    showSenderNames:
                                        panelCategory == familyCategoryChannel,
                                  ),
                                ),
                              ],
                            ),
                ),
                if (showAiAssist && !isReadOnly && !_hcCountdownActive)
                  Positioned(
                    right: ChatAiAssistButton.rightInset,
                    bottom: ChatAiAssistButton.bottomInset,
                    child: ChatAiAssistButton(
                      enabled: !_sending && _controller.text.trim().isNotEmpty,
                      onPressed: () => runAiAssistFlow(
                        context: context,
                        app: app,
                        controller: _controller,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (!isReadOnly)
          _hcCountdownActive
              ? MessageSendCountdownBar(
                  secondsRemaining: _hcSecondsRemaining,
                  onCancel: _cancelHcCountdown,
                  childPanelChrome: childPanelChrome,
                )
              : MessageComposeBar(
                  controller: _controller,
                  pendingAttachments: _pendingAttachments,
                  onPickAttachment: _pickAttachment,
                  onRemoveAttachment: _removeAttachment,
                  onSend: _handleSendTap,
                  sending: _sending,
                  onChanged: (_) => setState(() {}),
                  childPanelChrome: childPanelChrome,
                ),
      ],
    );
  }
}
