import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/messaging_categories.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../providers/messaging_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/brand_text.dart';
import '../../theme/brand_tokens.dart';
import '../../utils/app_browser_back.dart';
import '../../utils/layout_utils.dart';
import '../../utils/message_tag_search.dart';
import '../../utils/messaging_helpers.dart';
import '../../widgets/app_content_shell.dart';
import '../../widgets/brand_button.dart';
import '../../widgets/brand_page_header.dart';
import '../../widgets/floating_bottom_nav_shell.dart';
import '../../widgets/parent_tab_scaffold.dart';
import 'messaging_navigation.dart';
import 'thread_screen.dart';
import 'widgets/chat_brand_line.dart';
import 'widgets/e2e_message_text.dart';
import 'widgets/inline_chat_panel.dart';
import 'widgets/new_thread_sheet.dart';
import 'widgets/thread_tile.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';

export 'thread_screen.dart';

class MessagingScreen extends StatefulWidget {
  final String? openThreadId;
  final int openThreadRequestId;
  final String? openCategory;
  final int openCategoryRequestId;
  final VoidCallback? onReturnTab;
  final bool familyOnly;
  final bool isTabActive;

  const MessagingScreen({
    super.key,
    this.openThreadId,
    this.openThreadRequestId = 0,
    this.openCategory,
    this.openCategoryRequestId = 0,
    this.onReturnTab,
    this.familyOnly = false,
    this.isTabActive = true,
  });

  @override
  State<MessagingScreen> createState() => MessagingScreenState();
}

enum _ChatListTab { all, unread, family, schedule }

class MessagingScreenState extends State<MessagingScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _searchExpanded = false;
  String? _conversationThreadId;
  String? _conversationCategory;
  bool _conversationAllowsPrivateTags = false;
  bool _returnToPreviousTab = false;
  _ChatListTab _listTab = _ChatListTab.all;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _ChatListTab.values.length,
      vsync: this,
      initialIndex: _listTab.index,
    );
    _tabController.addListener(_onTabControllerTick);
    _searchController.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _loadThreads(context);
    });

    if (widget.openThreadId != null) {
      _scheduleOpenThread(widget.openThreadId!, returnToPreviousTab: true);
    } else if (widget.openCategory != null) {
      _scheduleOpenCategory(widget.openCategory!, returnToPreviousTab: true);
    }
  }

  void _onTabControllerTick() {
    if (_tabController.indexIsChanging) {
      return;
    }
    final next = _ChatListTab.values[_tabController.index];
    if (next == _listTab) {
      return;
    }
    _onChatFilterSelected(next);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabControllerTick);
    _tabController.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(MessagingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.openThreadRequestId != oldWidget.openThreadRequestId &&
        widget.openThreadId != null) {
      _scheduleOpenThread(widget.openThreadId!, returnToPreviousTab: true);
    } else if (widget.openCategoryRequestId !=
            oldWidget.openCategoryRequestId &&
        widget.openCategory != null) {
      _scheduleOpenCategory(widget.openCategory!, returnToPreviousTab: true);
    }
  }

  void _scheduleOpenCategory(
    String category, {
    bool returnToPreviousTab = false,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _openCategoryConversation(
        category,
        returnToPreviousTab: returnToPreviousTab,
      );
    });
  }

  void _scheduleOpenThread(
    String threadId, {
    bool returnToPreviousTab = false,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        _openThreadById(threadId, returnToPreviousTab: returnToPreviousTab),
      );
    });
  }

  void _openCategoryConversation(
    String category, {
    bool returnToPreviousTab = false,
  }) {
    markBrowserHistoryForward();
    setState(() {
      _conversationCategory = category;
      _conversationThreadId = null;
      _conversationAllowsPrivateTags = category != familyCategoryChannel;
      _returnToPreviousTab = returnToPreviousTab;
    });
  }

  void _openThreadConversation(
    String threadId, {
    bool returnToPreviousTab = false,
    bool allowPrivateTags = true,
  }) {
    markBrowserHistoryForward();
    setState(() {
      _conversationThreadId = threadId;
      _conversationCategory = null;
      _conversationAllowsPrivateTags = allowPrivateTags;
      _returnToPreviousTab = returnToPreviousTab;
    });
  }

  void _closeConversation() {
    final shouldReturn = _returnToPreviousTab;
    setState(() {
      _conversationThreadId = null;
      _conversationCategory = null;
      _conversationAllowsPrivateTags = false;
      _returnToPreviousTab = false;
    });
    if (shouldReturn) {
      widget.onReturnTab?.call();
    }
  }

  Future<void> _openThreadById(
    String threadId, {
    bool returnToPreviousTab = false,
  }) async {
    if (!mounted) {
      return;
    }

    final messaging = context.read<MessagingProvider>();
    var thread = messaging.getThreadById(threadId);

    if (thread == null) {
      final appProvider = context.read<AppProvider>();
      await messaging.loadThreads(
        viewerUserId: appProvider.currentUser?.id,
        notifyEnabled: false,
      );
      if (!mounted) {
        return;
      }
      thread = messaging.getThreadById(threadId);
    }

    if (thread == null || !mounted) {
      return;
    }

    final category = categoryChannelForThread(thread);
    if (category != null) {
      _openCategoryConversation(
        category,
        returnToPreviousTab: returnToPreviousTab,
      );
      return;
    }

    _openThreadConversation(
      thread.id,
      returnToPreviousTab: returnToPreviousTab,
      allowPrivateTags: true,
    );
  }

  void _loadThreads(BuildContext context) {
    final appProvider = context.read<AppProvider>();
    if (appProvider.isDemoMode) {
      return;
    }
    context.read<MessagingProvider>().loadThreads(
          viewerUserId: appProvider.currentUser?.id,
          notifyEnabled:
              appProvider.notifyMessages && !appProvider.highConflictMode,
        );
  }

  /// Handles in-tab back navigation. Returns true when consumed.
  bool handleBack() {
    if (_conversationThreadId != null || _conversationCategory != null) {
      _closeConversation();
      return true;
    }
    if (_isCategoryFilterTab) {
      setState(() => _listTab = _ChatListTab.all);
      return true;
    }
    return false;
  }

  bool get _isCategoryFilterTab =>
      _listTab == _ChatListTab.family || _listTab == _ChatListTab.schedule;

  bool get _hasInternalBackState =>
      _conversationThreadId != null ||
      _conversationCategory != null ||
      _isCategoryFilterTab;

  bool get hasInternalNavigation => _hasInternalBackState;

  Widget _buildConversationBackHeader({
    required BuildContext context,
    required String title,
    required VoidCallback onBack,
    String? subtitle,
    String? letter,
    Color? letterTint,
  }) {
    // letter / letterTint kept for call-site compatibility; initials removed.
    final _ = (letter, letterTint);
    return ColoredBox(
      color: BrandTokens.bg,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: context.tr('Wróć'),
                    child: InkWell(
                      onTap: onBack,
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
                          title,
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
                        if (subtitle != null && subtitle.isNotEmpty)
                          Text(
                            subtitle,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.isTabActive || !_hasInternalBackState,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && widget.isTabActive) {
          handleBack();
        }
      },
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final messaging = context.watch<MessagingProvider>();
    final user = context.watch<AppProvider>().currentUser;
    final childFamilyOnly = widget.familyOnly || user?.role == UserRole.child;

    if (childFamilyOnly) {
      // Child viewer: title is "Czat" in the child chrome header (Stage 7b).
      // Parents keep "Z dziećmi". Channel id stays familyCategoryChannel.
      final isChildViewer = user?.role == UserRole.child;
      final familyTitle = isChildViewer
          ? context.tr('Czat')
          : context.tr(familyCategoryDisplayLabel);
      return Scaffold(
        backgroundColor: AppTheme.surfaceColor,
        appBar: isChildViewer
            ? null
            : AppBar(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.textPrimary,
                elevation: 0.5,
                title: Text(familyTitle),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    tooltip: context.tr('Odśwież wiadomości'),
                    onPressed: () => _loadThreads(context),
                  ),
                ],
              ),
        body: InlineCategoryChatPanel(
          key: const ValueKey(familyCategoryChannel),
          category: familyCategoryChannel,
          allowPrivateTags: false,
        ),
      );
    }

    final twoPane = useTwoPaneLayout(context);
    // Category chats (Z dziećmi / Zmiana grafiku) stay full-width — the
    // master–detail split is only for Wszystkie / Nieprzeczytane thread lists.
    final categoryTabFullWidth =
        _listTab == _ChatListTab.family || _listTab == _ChatListTab.schedule;
    if (twoPane && !categoryTabFullWidth) {
      return _buildTwoPane(context, messaging, user);
    }

    if (_conversationThreadId != null) {
      return ThreadScreen(
        key: ValueKey(_conversationThreadId),
        threadId: _conversationThreadId!,
        onBack: _closeConversation,
        allowPrivateTags:
            _conversationAllowsPrivateTags && user?.role != UserRole.observer,
      );
    }

    if (_conversationCategory != null) {
      final isReadOnly = user?.role == UserRole.observer;
      return Scaffold(
        backgroundColor: AppTheme.surfaceColor,
        body: Column(
          children: [
            _buildConversationBackHeader(
              context: context,
              title: context.tr(
                messagingCategoryLabel(_conversationCategory!),
              ),
              subtitle: _conversationCategory == allTabLabel
                  ? context.tr('drugi rodzic')
                  : context.tr(
                      categoryChannelSubtitle(_conversationCategory!),
                    ),
              letterTint: _conversationCategory == scheduleCategoryChannel
                  ? BrandTokens.solaceSoft
                  : _conversationCategory == familyCategoryChannel
                      ? BrandTokens.hair
                      : BrandTokens.parentB,
              onBack: _closeConversation,
            ),
            Expanded(
              child: InlineCategoryChatPanel(
                key: ValueKey(_conversationCategory),
                category: _conversationCategory,
                allowPrivateTags: _conversationAllowsPrivateTags && !isReadOnly,
              ),
            ),
          ],
        ),
      );
    }

    return _buildThreadList(context, messaging, user);
  }

  Widget _buildTwoPane(
    BuildContext context,
    MessagingProvider messaging,
    AppUser? user,
  ) {
    final isReadOnly = user?.role == UserRole.observer;
    return _buildChatListScaffold(
      context: context,
      messaging: messaging,
      user: user,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 360,
            child: _wrapListCard(
              context: context,
              showCornerSearch: true,
              showNewThread: !isReadOnly,
              child: _buildListBody(context, messaging, user),
            ),
          ),
          Expanded(child: _buildDetailPane(context, user)),
        ],
      ),
    );
  }

  Widget _buildDetailPane(BuildContext context, AppUser? user) {
    final isReadOnly = user?.role == UserRole.observer;

    if (_conversationThreadId != null) {
      return ThreadScreen(
        key: ValueKey(_conversationThreadId),
        threadId: _conversationThreadId!,
        onBack: _closeConversation,
        allowPrivateTags: _conversationAllowsPrivateTags && !isReadOnly,
      );
    }

    if (_conversationCategory != null) {
      return Column(
        children: [
          _buildConversationBackHeader(
            context: context,
            title: context.tr(
              messagingCategoryLabel(_conversationCategory!),
            ),
            subtitle: _conversationCategory == allTabLabel
                ? context.tr('drugi rodzic')
                : context.tr(
                    categoryChannelSubtitle(_conversationCategory!),
                  ),
            letterTint: _conversationCategory == scheduleCategoryChannel
                ? BrandTokens.solaceSoft
                : _conversationCategory == familyCategoryChannel
                    ? BrandTokens.hair
                    : BrandTokens.parentB,
            onBack: _closeConversation,
          ),
          Expanded(
            child: InlineCategoryChatPanel(
              key: ValueKey(_conversationCategory),
              category: _conversationCategory,
              allowPrivateTags: _conversationAllowsPrivateTags && !isReadOnly,
            ),
          ),
        ],
      );
    }

    return Center(
      child: Text(
        context.tr('Wybierz wątek z listy'),
        style: TextStyle(color: AppTheme.textSecondary),
      ),
    );
  }

  Widget _buildThreadList(
    BuildContext context,
    MessagingProvider messaging,
    AppUser? user,
  ) {
    if (_isCategoryFilterTab) {
      return _buildMessagingChrome(
        context: context,
        body: _buildCategoryFilterChat(context, messaging, user),
      );
    }
    final isReadOnly = user?.role == UserRole.observer;
    return _buildChatListScaffold(
      context: context,
      messaging: messaging,
      user: user,
      body: _wrapListCard(
        context: context,
        showCornerSearch: true,
        showNewThread: !isReadOnly,
        child: _buildListBody(context, messaging, user),
      ),
    );
  }

  /// Minimal chrome when showing a predefined category conversation.
  Widget _buildMessagingChrome({
    required BuildContext context,
    required Widget body,
  }) {
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppTheme.surfaceColor,
      body: AppContentShell(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: top + 4),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  /// Brzoskwiniowa karta nagłówka (tylko ona); filtry i lista stoją na bg.
  Widget _buildChatListScaffold({
    required BuildContext context,
    required MessagingProvider messaging,
    required AppUser? user,
    required Widget body,
  }) {
    final viewerId = user?.id;
    final unreadCount = viewerId == null
        ? 0
        : countUnreadMessagesForViewer(messaging.threads, viewerId);
    final threadCount = messaging.threads.where(isAllTabThread).length;
    final workspaceName =
        context.watch<AppProvider>().currentWorkspace?.name.trim() ?? '';
    final eyebrow = workspaceName.isEmpty ? '' : workspaceName.toUpperCase();
    final meta = context
        .tr('{n} rozmów · {m} nieprzeczytane')
        .replaceAll('{n}', '$threadCount')
        .replaceAll('{m}', '$unreadCount');
    final onBack = widget.onReturnTab;
    return ParentTabScaffold(
      headerHeight: brandPageHeaderHeight(
        context,
        hasBack: onBack != null,
        hasEyebrow: eyebrow.isNotEmpty,
        hasMeta: true,
      ),
      extraTopGap: kBrandPageHeaderTopGap,
      headerColor: BrandTokens.highlight,
      header: BrandPageHeader(
        title: context.tr('Czat'),
        eyebrow: eyebrow,
        meta: meta,
        onBack: onBack,
      ),
      body: body,
    );
  }

  void _onChatFilterSelected(_ChatListTab tab) {
    if (tab == _ChatListTab.family || tab == _ChatListTab.schedule) {
      markBrowserHistoryForward();
    }
    setState(() {
      _listTab = tab;
      _conversationThreadId = null;
      _conversationCategory = null;
    });
    if (_tabController.index != tab.index) {
      _tabController.animateTo(tab.index);
    }
  }

  Widget _buildCornerSearch(BuildContext context, {required bool liftForFab}) {
    final labelStyle = BrandText.s.copyWith(
      color: BrandTokens.ink,
      fontWeight: FontWeight.w600,
    );
    if (!_searchExpanded) {
      return Semantics(
        button: true,
        label: context.tr('Szukaj'),
        child: TextButton(
          onPressed: () {
            setState(() => _searchExpanded = true);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _searchFocus.requestFocus();
              }
            });
          },
          style: BrandButtonStyles.surface(
            context,
            background: BrandTokens.bg,
            foreground: BrandTokens.ink,
            side: const BorderSide(
              color: BrandTokens.lineColor,
              width: BrandTokens.lineWidth,
            ),
            variant: BrandButtonVariant.secondary,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            minimumSize: const Size(BrandTokens.tap, BrandTokens.tap),
          ),
          child: Text(context.tr('Szukaj'), style: labelStyle),
        ),
      );
    }

    return Material(
      color: BrandTokens.bg,
      child: SizedBox(
        width: liftForFab ? 220 : 260,
        child: TextField(
          controller: _searchController,
          focusNode: _searchFocus,
          style: BrandText.s.copyWith(color: BrandTokens.ink),
          decoration: InputDecoration(
            hintText: context.tr('Szukaj w rozmowach'),
            hintStyle: BrandText.s.copyWith(color: BrandTokens.muted),
            isDense: true,
            filled: true,
            fillColor: BrandTokens.bg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            suffixIcon: Semantics(
              button: true,
              label: context.tr('Zamknij szukanie'),
              child: IconButton(
                icon: Text(
                  '×',
                  style: BrandText.m.copyWith(color: BrandTokens.muted),
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: BrandTokens.tap,
                  minHeight: BrandTokens.tap,
                ),
                tooltip: context.tr('Zamknij szukanie'),
                onPressed: () {
                  _searchController.clear();
                  _searchFocus.unfocus();
                  setState(() => _searchExpanded = false);
                },
              ),
            ),
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.zero,
              borderSide: BorderSide(color: BrandTokens.lineColor, width: 1),
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.zero,
              borderSide: BorderSide(color: BrandTokens.lineColor, width: 1),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.zero,
              borderSide: BorderSide(color: BrandTokens.brand, width: 1),
            ),
          ),
        ),
      ),
    );
  }

  Widget _wrapListCard({
    required BuildContext context,
    required Widget child,
    required bool showCornerSearch,
    required bool showNewThread,
  }) {
    // Phone: clear floating bottom nav (same inset as compose bar).
    final bottomClearance = isExpandedBreakpoint(context)
        ? BrandTokens.space8
        : FloatingBottomNavShell.contentBottomInset(context);
    final hasActions = showNewThread || showCornerSearch;
    return ColoredBox(
      color: BrandTokens.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: BrandTokens.space12),
          _buildFilterRow(context),
          const SizedBox(height: BrandTokens.space12),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: bottomClearance,
                    ),
                    child: child,
                  ),
                ),
                if (hasActions)
                  Positioned(
                    right: BrandTokens.gutter,
                    bottom: bottomClearance + BrandTokens.space12,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (showCornerSearch)
                          _buildCornerSearch(context, liftForFab: false),
                        if (showCornerSearch && showNewThread)
                          const SizedBox(height: BrandTokens.space8),
                        if (showNewThread) _buildNewThreadButton(context),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Osobne prostokąty filtrów, przewijane poziomo (C-WA).
  Widget _buildFilterRow(BuildContext context) {
    final messaging = context.watch<MessagingProvider>();
    final viewerId = context.watch<AppProvider>().currentUser?.id;
    final unreadCount = viewerId == null
        ? 0
        : countUnreadMessagesForViewer(messaging.threads, viewerId);
    final filters = <(_ChatListTab, String)>[
      (_ChatListTab.all, context.tr(allTabDisplayLabel)),
      (_ChatListTab.unread, context.tr('Nieprzeczytane')),
      (_ChatListTab.family, context.tr(familyCategoryDisplayLabel)),
      (_ChatListTab.schedule, context.tr(scheduleCategoryChannel)),
    ];
    return SizedBox(
      height: 36,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: BrandTokens.gutter),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < filters.length; i++) ...[
              if (i > 0) const SizedBox(width: BrandTokens.space8),
              _ChatFilterChip(
                label: filters[i].$2,
                selected: _listTab == filters[i].$1,
                badge: filters[i].$1 == _ChatListTab.unread && unreadCount > 0
                    ? '$unreadCount'
                    : null,
                onTap: () => _onChatFilterSelected(filters[i].$1),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNewThreadButton(BuildContext context) {
    // Przycisk marki: subtelna głębia + natychmiastowe wciśnięcie.
    return Semantics(
      button: true,
      label: context.tr('Nowy wątek'),
      child: SizedBox(
        height: BrandTokens.tap,
        child: TextButton(
          onPressed: () => _newThread(context),
          style: BrandButtonStyles.surface(
            context,
            background: BrandTokens.brand,
            foreground: BrandTokens.onBrand,
            variant: BrandButtonVariant.primary,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            minimumSize: const Size(BrandTokens.tap, BrandTokens.tap),
            textStyle: BrandText.s.copyWith(fontWeight: FontWeight.w600),
          ),
          child: Text('+  ${context.tr('Nowy wątek')}'),
        ),
      ),
    );
  }

  Widget _buildCategoryFilterChat(
    BuildContext context,
    MessagingProvider messaging,
    AppUser? user,
  ) {
    final isReadOnly = user?.role == UserRole.observer;
    if (_listTab == _ChatListTab.family) {
      return Column(
        children: [
          _buildConversationBackHeader(
            context: context,
            title: context.tr(familyCategoryDisplayLabel),
            subtitle:
                context.tr(categoryChannelSubtitle(familyCategoryChannel)),
            letterTint: BrandTokens.hair,
            onBack: () => handleBack(),
          ),
          const Expanded(
            child: InlineCategoryChatPanel(
              key: ValueKey(familyCategoryChannel),
              category: familyCategoryChannel,
              allowPrivateTags: false,
            ),
          ),
        ],
      );
    }
    return Column(
      children: [
        _buildConversationBackHeader(
          context: context,
          title: context.tr(scheduleCategoryChannel),
          subtitle:
              context.tr(categoryChannelSubtitle(scheduleCategoryChannel)),
          letterTint: BrandTokens.solaceSoft,
          onBack: () => handleBack(),
        ),
        Expanded(
          child: InlineCategoryChatPanel(
            key: const ValueKey(scheduleCategoryChannel),
            category: scheduleCategoryChannel,
            allowPrivateTags: !isReadOnly,
          ),
        ),
      ],
    );
  }

  Widget _buildListBody(
    BuildContext context,
    MessagingProvider messaging,
    AppUser? user,
  ) {
    final searchQuery = parseMessageSearchQuery(_searchController.text);
    final searchedThreads = messaging.threads
        .where(
          (thread) => threadMatchesAllTabSearch(
            thread: thread,
            query: searchQuery,
            tagsByMessageId: messaging.tagsByMessageId,
          ),
        )
        .toList()
      ..sort((a, b) => b.lastActivity.compareTo(a.lastActivity));

    final allThreads = searchedThreads.where(isAllTabThread).toList();

    if (_listTab == _ChatListTab.unread) {
      return _buildUnreadMessagesList(
        context,
        messaging,
        user,
        messaging.threads,
        searchQuery: searchQuery,
      );
    }

    return _buildThreadsScroll(
      context,
      messaging,
      user,
      allThreads,
      emptyLabel: context.tr('Brak wątków'),
    );
  }

  Widget _buildUnreadMessagesList(
    BuildContext context,
    MessagingProvider messaging,
    AppUser? user,
    List<MessageThread> threads, {
    MessageSearchQuery searchQuery =
        const MessageSearchQuery(text: '', tags: []),
  }) {
    final viewerId = user?.id;
    final items = <({MessageThread thread, Message message})>[];
    if (viewerId != null) {
      for (final item in collectUnreadMessagesForViewer(threads, viewerId)) {
        if (searchQuery.isEmpty ||
            messageMatchesAllTabSearch(
              message: item.message,
              query: searchQuery,
              tagsByMessageId: messaging.tagsByMessageId,
            ) ||
            threadMatchesAllTabSearch(
              thread: item.thread,
              query: searchQuery,
              tagsByMessageId: messaging.tagsByMessageId,
            )) {
          items.add(item);
        }
      }
    }

    return RefreshIndicator(
      onRefresh: () async => _loadThreads(context),
      child: messaging.isLoading && messaging.threads.isEmpty
          ? Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 80),
                    Center(
                      child: Text(
                        context.tr('Brak nieprzeczytanych wiadomości'),
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 120),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _UnreadMessageTile(
                      thread: item.thread,
                      message: item.message,
                      onTap: () => _openThreadById(item.thread.id),
                    );
                  },
                ),
    );
  }

  Widget _buildThreadsScroll(
    BuildContext context,
    MessagingProvider messaging,
    AppUser? user,
    List<MessageThread> threads, {
    required String emptyLabel,
  }) {
    return RefreshIndicator(
      onRefresh: () async => _loadThreads(context),
      child: messaging.isLoading && messaging.threads.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : threads.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 80),
                    Center(
                      child: Text(
                        emptyLabel,
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                    ),
                  ],
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 120),
                  itemCount: threads.length,
                  itemBuilder: (context, index) {
                    final thread = threads[index];
                    return ThreadTile(
                      thread: thread,
                      viewerUserId: user?.id,
                      selected: thread.id == _conversationThreadId,
                      onTap: () => _openThreadById(thread.id),
                    );
                  },
                ),
    );
  }

  Future<void> _newThread(BuildContext context) async {
    final thread = await showModalBottomSheet<MessageThread>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      backgroundColor: BrandTokens.paper,
      builder: (_) => const NewThreadSheet(),
    );

    if (!context.mounted || thread == null) {
      return;
    }

    ScaffoldMessenger.of(context).showTopSnackBar(
      SnackBar(
        content: Text(
          context
              .tr('Wątek „{subject}” został utworzony')
              .replaceAll('{subject}', thread.subject),
        ),
        backgroundColor: AppTheme.successColor,
      ),
    );

    _openThreadConversation(thread.id, allowPrivateTags: true);
  }
}

class _ChatFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final String? badge;
  final VoidCallback onTap;

  const _ChatFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? BrandTokens.onBrand : BrandTokens.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? BrandTokens.brand : BrandTokens.bg,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(
            color: BrandTokens.lineColor,
            width: BrandTokens.lineWidth,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: BrandText.s.copyWith(
                    color: fg,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    height: 1.0,
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    badge!,
                    style: BrandText.xs.copyWith(
                      color: selected ? BrandTokens.onBrand : BrandTokens.brand,
                      letterSpacing: 0,
                      height: 1.0,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UnreadMessageTile extends StatelessWidget {
  final MessageThread thread;
  final Message message;
  final VoidCallback onTap;

  const _UnreadMessageTile({
    required this.thread,
    required this.message,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final title = threadListTitle(thread);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: BrandTokens.hair,
              width: BrandTokens.hairlineWidth,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr(title),
                    style: BrandText.h1.copyWith(color: BrandTokens.ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${message.senderName}: ',
                        style: BrandText.s.copyWith(color: BrandTokens.muted),
                      ),
                      Expanded(
                        child: message.needsDecryption
                            ? E2eMessageText(
                                message: message,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: BrandText.s.copyWith(
                                  color: BrandTokens.muted,
                                ),
                              )
                            : Text(
                                message.content.trim().isEmpty
                                    ? (message.attachments.isNotEmpty
                                        ? context.tr('Załącznik')
                                        : '…')
                                    : message.content,
                                style: BrandText.s.copyWith(
                                  color: BrandTokens.muted,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _formatUnreadTime(message.sentAt),
              style: BrandText.xs.copyWith(
                color: BrandTokens.action,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatUnreadTime(DateTime dt) {
  final now = DateTime.now();
  final diff = now.difference(dt);
  if (diff.inMinutes < 60) {
    return '${diff.inMinutes}m';
  }
  if (diff.inHours < 24) {
    return '${diff.inHours}h';
  }
  return '${diff.inDays}d';
}
