import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/messaging_categories.dart';
import '../../../models/models.dart';
import '../../../providers/app_provider.dart';
import '../../../providers/calendar_provider.dart';
import '../../../providers/exports_provider.dart';
import '../../../providers/messaging_provider.dart';
import '../../../providers/offline_sync_provider.dart';
import '../../../services/message_attachment_service.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../utils/messaging_helpers.dart';
import '../../../utils/swap_message_utils.dart';
import '../../../widgets/message_compose_bar.dart';
import '../../../widgets/message_send_countdown_bar.dart';
import 'ai_assist_flow.dart';
import 'chat_follow_scroll.dart';
import 'widgets/chat_ai_assist_button.dart';
import 'widgets/chat_brand_line.dart';
import 'widgets/e2e_chat_gate.dart';
import 'widgets/thread_messages_list.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';

class ThreadScreen extends StatefulWidget {
  final String threadId;
  final VoidCallback? onBack;
  final bool allowPrivateTags;

  const ThreadScreen({
    super.key,
    required this.threadId,
    this.onBack,
    this.allowPrivateTags = false,
  });

  @override
  State<ThreadScreen> createState() => ThreadScreenState();
}

class ThreadScreenState extends State<ThreadScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final ChatFollowScroll _followScroll =
      ChatFollowScroll(_scrollController);
  Timer? _livePollTimer;
  Timer? _hcCountdownTimer;
  int _hcSecondsRemaining = 0;
  bool _sending = false;
  final List<PendingMessageAttachment> _pendingAttachments = [];

  bool get _hcCountdownActive => _hcCountdownTimer != null;

  /// null = still gating E2E; true = ready; false = cancelled (navigating away).
  bool? _e2eReady;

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

  void _pollThreadMessages() {
    final appProvider = context.read<AppProvider>();
    context.read<MessagingProvider>().loadThreads(
          viewerUserId: appProvider.currentUser?.id,
          notifyEnabled: false,
          silent: true,
        );
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  void initState() {
    super.initState();
    _followScroll.attach();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_gateE2eThenStart());
    });
  }

  Future<void> _gateE2eThenStart() async {
    if (!mounted) {
      return;
    }
    final ready = await ensureE2eUnlockedForChat(context);
    if (!mounted) {
      return;
    }
    if (!ready) {
      setState(() => _e2eReady = false);
      _handleBack();
      return;
    }
    setState(() => _e2eReady = true);
    _startThreadSession();
  }

  void _startThreadSession() {
    final userId = context.read<AppProvider>().currentUser?.id;
    if (userId == null) {
      return;
    }
    context.read<MessagingProvider>().markThreadRead(
          widget.threadId,
          viewerUserId: userId,
        );
    final thread =
        context.read<MessagingProvider>().getThreadById(widget.threadId);
    if (isSwapScheduleThread(thread?.category)) {
      unawaited(context.read<CalendarProvider>().load(silent: true));
    }
    _pollThreadMessages();
    context.read<OfflineSyncProvider>().pollMessagingNow();

    _livePollTimer?.cancel();
    _livePollTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) {
        if (!mounted) {
          return;
        }
        _pollThreadMessages();
      },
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

  @override
  Widget build(BuildContext context) {
    if (_e2eReady != true) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final app = context.watch<AppProvider>();
    final user = app.currentUser;
    final isReadOnly = user?.role == UserRole.observer;
    final childPanelChrome = user?.role == UserRole.child;
    final showAiAssist = !childPanelChrome && app.aiAssistantAvailable;
    final thread =
        context.watch<MessagingProvider>().getThreadById(widget.threadId);

    if (thread == null) {
      return Scaffold(
        body: Center(
          child: Text(context.tr('Nie znaleziono watku.')),
        ),
      );
    }

    final viewerId = user?.id;
    if (viewerId != null && threadHasUnreadForViewer(thread, viewerId)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        context.read<MessagingProvider>().markThreadRead(
              widget.threadId,
              viewerUserId: viewerId,
            );
      });
    }

    _followScroll.syncMessages(
      count: thread.messages.length,
      lastMessageId: thread.messages.isEmpty ? null : thread.messages.last.id,
    );

    final canPopRoute = widget.onBack == null && Navigator.of(context).canPop();

    return PopScope(
      canPop: canPopRoute,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        backgroundColor: BrandTokens.bg,
        // Parent dashboard Scaffold already avoids the keyboard. Nested
        // resize would shrink the thread twice and shove the compose bar up.
        resizeToAvoidBottomInset: false,
        body: Column(
          children: [
            ColoredBox(
              color: BrandTokens.bg,
              child: SafeArea(
                bottom: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                      child: Row(
                        children: [
                          Semantics(
                            button: true,
                            label: context.tr('Wróć'),
                            child: InkWell(
                              onTap: _handleBack,
                              child: const SizedBox(
                                width: 44,
                                height: 44,
                                child: Center(
                                  child: Text(
                                    '←',
                                    style: TextStyle(
                                      fontSize: 22,
                                      color: BrandTokens.ink,
                                      height: 1,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  context.tr(threadListTitle(thread)),
                                  style: BrandText.hero.copyWith(
                                    color: BrandTokens.ink,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w400,
                                    height: 1.1,
                                    letterSpacing: -0.26,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  isParentsInboxChannel(thread)
                                      ? context.tr('drugi rodzic')
                                      : context.tr(
                                          categoryChannelSubtitle(
                                            isCategoryChannel(thread) ||
                                                    isScheduleChannel(thread) ||
                                                    isFamilyChannel(thread)
                                                ? (thread.category ==
                                                        'Finansowe'
                                                    ? 'Finanse'
                                                    : thread.category)
                                                : thread.category,
                                          ),
                                        ),
                                  style: BrandText.xs.copyWith(
                                    color: BrandTokens.muted,
                                    letterSpacing: 0,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: context.tr('Eksportuj wątek'),
                            child: InkWell(
                              onTap: () => _exportThread(context),
                              child: SizedBox(
                                width: 44,
                                height: 44,
                                child: Center(
                                  child: Text(
                                    '→',
                                    style: BrandText.m
                                        .copyWith(color: BrandTokens.olive),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const ChatBrandLine(
                      lineHeight: 2,
                      markerWidth: 16,
                      markerHeight: 8,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ColoredBox(
                color: imessageChatBackground,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ThreadMessagesList(
                        messages: thread.messages,
                        threadId: widget.threadId,
                        threadCategory: thread.category,
                        viewerUserId: user?.id,
                        scrollController: _scrollController,
                        allowPrivateTags: widget.allowPrivateTags,
                        showSenderNames: isFamilyChannel(thread),
                      ),
                    ),
                    if (showAiAssist && !isReadOnly && !_hcCountdownActive)
                      Positioned(
                        right: ChatAiAssistButton.rightInset,
                        bottom: ChatAiAssistButton.bottomInset,
                        child: ChatAiAssistButton(
                          enabled:
                              !_sending && _controller.text.trim().isNotEmpty,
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

            // Input area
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
        ),
      ),
    );
  }

  Future<void> _handleSendTap() async {
    final content = _controller.text.trim();
    if (content.isEmpty && _pendingAttachments.isEmpty) {
      return;
    }
    if (_sending || _hcCountdownActive) {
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
    if (content.isEmpty && _pendingAttachments.isEmpty) {
      return;
    }

    setState(() => _sending = true);
    final attachments =
        _pendingAttachments.map((item) => item.toApiPayload()).toList();
    final messaging = context.read<MessagingProvider>();
    final existing = messaging.getThreadById(widget.threadId);
    String? channelCategory;
    if (existing != null) {
      if (isParentsInboxChannel(existing)) {
        channelCategory = allTabLabel;
      } else if (isFamilyChannel(existing)) {
        channelCategory = familyCategoryChannel;
      } else if (isScheduleChannel(existing)) {
        channelCategory = scheduleCategoryChannel;
      } else if (isCategoryChannel(existing)) {
        channelCategory =
            existing.category == 'Finansowe' ? 'Finanse' : existing.category;
      }
    }
    final sent = await messaging.sendMessage(
      threadId: widget.threadId,
      content: content,
      tone: MessageTone.neutral,
      attachments: attachments,
      channelCategory: channelCategory,
      parentUserIds: context.read<AppProvider>().parentMemberIds,
    );

    if (!mounted) {
      return;
    }

    setState(() => _sending = false);
    if (sent == null) {
      final err = context.read<MessagingProvider>().error;
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(err ?? context.tr('Nie udało się wysłać wiadomości.')),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    _controller.clear();
    setState(() {
      _pendingAttachments.clear();
    });
    _followScroll.followLatest();
  }

  void _exportThread(BuildContext context) {
    final thread =
        context.read<MessagingProvider>().getThreadById(widget.threadId);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(context.tr('Eksport wątku')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Watek: ${thread?.subject ?? 'Brak'}'),
            Text('Wiadomosci: ${thread?.messages.length ?? 0}'),
            SizedBox(height: 12),
            const Text(
              'Eksport bedzie zawieral:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const Text('• JSON pakietu wiadomosci'),
            const Text('• Manifest integralnosci SHA-256'),
            const Text('• Metadane: czas, nadawca, dostarczenie'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('Anuluj')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BrandTokens.buttonBorderRadius,
              ),
            ),
            onPressed: () async {
              Navigator.pop(context);
              final thread = context
                  .read<MessagingProvider>()
                  .getThreadById(widget.threadId);
              if (thread == null) {
                return;
              }

              final created =
                  await context.read<ExportsProvider>().createExport(
                        type: ExportType.messages,
                        fromDate: thread.messages.isEmpty
                            ? DateTime.now()
                            : thread.messages.first.sentAt,
                        toDate: thread.messages.isEmpty
                            ? DateTime.now()
                            : thread.messages.last.sentAt,
                        threadId: thread.id,
                      );

              if (!context.mounted || created == null) {
                return;
              }

              final saved = await context
                  .read<ExportsProvider>()
                  .saveExportAsPdf(
                    created,
                    languageCode: Localizations.localeOf(context).languageCode,
                  );

              if (!context.mounted) {
                return;
              }

              final provider = context.read<ExportsProvider>();
              ScaffoldMessenger.of(context).showTopSnackBar(
                SnackBar(
                  content: Text(
                    saved
                        ? context.tr('Eksport wątku zapisany jako PDF.')
                        : provider.error ??
                            context.tr(
                                'Eksport utworzony, ale nie udało się zapisać PDF.'),
                  ),
                  backgroundColor:
                      saved ? AppTheme.successColor : AppTheme.errorColor,
                ),
              );
            },
            child: Text(context.tr('Generuj eksport')),
          ),
        ],
      ),
    );
  }
}
