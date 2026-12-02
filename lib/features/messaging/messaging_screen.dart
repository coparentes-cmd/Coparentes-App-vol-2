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
import '../../widgets/floating_bottom_nav_shell.dart';
import '../../widgets/parent_tab_scaffold.dart';
import 'messaging_navigation.dart';
import 'thread_screen.dart';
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
        child: Stack(
          clipBehavior: Clip.none,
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
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SizedBox(
                height: 2,
                child: ColoredBox(color: BrandTokens.lineColor),
              ),
            ),
            const Positioned(
              left: 0,
              bottom: -3,
              child: SizedBox(
                width: 16,
                height: 8,
                child: ColoredBox(color: BrandTokens.accent),
              ),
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
    final categoryTabFullWidth = _listTab == _ChatListTab.family ||
        _listTab == _ChatListTab.schedule;
    if (twoPane && !categoryTabFullWidth) {
      return _buildTwoPane(context, messaging, user);
    }

    if (_conversationThreadId != null) {
      return ThreadScreen(
        key: ValueKey(_conversationThreadId),
        threadId: _conversationThreadId!,
        onBack: _closeConversation,
        allowPrivateTags: _conversationAllowsPrivateTags &&
            user?.role != UserRole.observer,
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
                allowPrivateTags:
                    _conversationAllowsPrivateTags && !isReadOnly,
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
              allowPrivateTags:
                  _conversationAllowsPrivateTags && !isReadOnly,
            ),
          ),
        ],
      );
    }

    return Center(
      child: Text(context.tr('Wybierz wątek z listy'),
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

  /// Navy header matching Finanse: title + compact search + add; TabBar like Finanse.
  Widget _buildChatListScaffold({
    required BuildContext context,
    required MessagingProvider messaging,
    required AppUser? user,
    required Widget body,
  }) {
    final isReadOnly = user?.role == UserRole.observer;
    final viewerId = user?.id;
    final unreadCount = viewerId == null
        ? 0
        : countUnreadMessagesForViewer(messaging.threads, viewerId);
    final threadCount =
        messaging.threads.where(isAllTabThread).length;
    final workspaceName =
        context.watch<AppProvider>().currentWorkspace?.name.trim() ?? '';
    final eyebrow = workspaceName.isEmpty
        ? ''
        : workspaceName.toUpperCase();
    final meta = context
        .tr('{n} rozmów · {m} nieprzeczytane')
        .replaceAll('{n}', '$threadCount')
        .replaceAll('{m}', '$unreadCount');
    final titleRowHeight = parentTabResolvedHeaderHeight(
      context,
      ParentTabScaffold.toolbarHeight,
    );

    return ParentTabScaffold(
      headerHeight: titleRowHeight + 72,
      headerColor: BrandTokens.highlight,
      header: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          if (eyebrow.isNotEmpty)
            Positioned(
              left: 16,
              top: 10,
              right: 72,
              child: Text(
                eyebrow,
                style: BrandText.xs.copyWith(color: BrandTokens.ink),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          Positioned(
            left: 16,
            top: eyebrow.isEmpty ? 14 : 28,
            right: 72,
            child: Text(
              context.tr('Czat'),
              style: BrandText.hero.copyWith(
                color: BrandTokens.ink,
                fontSize: 44,
                height: 1.0,
                letterSpacing: -0.88,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Paski kolorów z mockupu (prawa krawędź karty)
          Positioned(
            right: 12,
            top: 14,
            child: Column(
              children: const [
                SizedBox(
                  width: 18,
                  height: 10,
                  child: ColoredBox(color: BrandTokens.lineColor),
                ),
                SizedBox(height: 3),
                SizedBox(
                  width: 18,
                  height: 10,
                  child: ColoredBox(color: BrandTokens.parentB),
                ),
                SizedBox(height: 3),
                SizedBox(
                  width: 18,
                  height: 10,
                  child: ColoredBox(color: BrandTokens.paper),
                ),
                SizedBox(height: 3),
                SizedBox(
                  width: 18,
                  height: 10,
                  child: ColoredBox(color: BrandTokens.accent),
                ),
                SizedBox(height: 3),
                SizedBox(
                  width: 18,
                  height: 10,
                  child: ColoredBox(color: BrandTokens.lineColor),
                ),
              ],
            ),
          ),
          // Turkusowa linia przez całą szerokość karty
          const Positioned(
            left: 0,
            right: 0,
            bottom: 36,
            child: SizedBox(
              height: 3,
              child: ColoredBox(color: BrandTokens.lineColor),
            ),
          ),
          // Koralowy znacznik na lewym końcu linii
          const Positioned(
            left: 0,
            bottom: 32,
            child: SizedBox(
              width: 22,
              height: 11,
              child: ColoredBox(color: BrandTokens.accent),
            ),
          ),
          Positioned(
            left: 16,
            bottom: 12,
            right: 16,
            child: Text(
              meta,
              style: BrandText.s.copyWith(color: BrandTokens.muted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      tabBar: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        labelColor: BrandTokens.ink,
        unselectedLabelColor: BrandTokens.muted,
        labelStyle: BrandText.s.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: BrandText.s,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: BrandTokens.olive, width: 2),
        ),
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        tabs: [
          Tab(text: context.tr(allTabDisplayLabel)),
          Tab(
            child: ListenableBuilder(
              listenable: _tabController,
              builder: (_, __) {
                final selected = _tabController.index == 1;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.tr('Nieprzeczytane'),
                      style: BrandText.s.copyWith(
                        color: selected ? BrandTokens.ink : BrandTokens.muted,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    if (unreadCount > 0) ...[
                      const SizedBox(width: 6),
                      Text(
                        '$unreadCount',
                        style: BrandText.xs.copyWith(
                          color: BrandTokens.action,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          Tab(text: context.tr(familyCategoryDisplayLabel)),
          Tab(text: context.tr(scheduleCategoryChannel)),
        ],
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
    final labelStyle = BrandText.h1.copyWith(color: BrandTokens.ink);
    if (!_searchExpanded) {
      return Semantics(
        button: true,
        label: context.tr('Szukaj'),
        child: InkWell(
          onTap: () {
            setState(() => _searchExpanded = true);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _searchFocus.requestFocus();
              }
            });
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: BrandTokens.tap,
              minHeight: BrandTokens.tap,
            ),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(context.tr('Szukaj'), style: labelStyle),
            ),
          ),
        ),
      );
    }

    return Material(
      color: BrandTokens.highlight,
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
    return Padding(
      padding: EdgeInsets.fromLTRB(
        BrandTokens.gutter,
        BrandTokens.space8,
        BrandTokens.gutter,
        bottomClearance,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: BrandTokens.highlight,
          border: Border.all(color: BrandTokens.lineColor, width: 1),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: showNewThread || showCornerSearch ? 64 : 0,
                ),
                child: child,
              ),
            ),
            if (showNewThread)
              Positioned(
                left: BrandTokens.space12,
                bottom: BrandTokens.space12,
                child: _buildNewThreadButton(context),
              ),
            if (showCornerSearch)
              Positioned(
                right: BrandTokens.space12,
                bottom: BrandTokens.space12,
                child: _buildCornerSearch(
                  context,
                  liftForFab: false,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewThreadButton(BuildContext context) {
    return Semantics(
      button: true,
      label: context.tr('Nowy wątek'),
      child: SizedBox(
        height: 52,
        child: FilledButton(
          onPressed: () => _newThread(context),
          style: FilledButton.styleFrom(
            backgroundColor: BrandTokens.action,
            foregroundColor: BrandTokens.actionFg,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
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
            subtitle: context.tr(categoryChannelSubtitle(familyCategoryChannel)),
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
          subtitle: context.tr(categoryChannelSubtitle(scheduleCategoryChannel)),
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
    MessageSearchQuery searchQuery = const MessageSearchQuery(text: '', tags: []),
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
                  padding: const EdgeInsets.only(bottom: 88),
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
                  padding: const EdgeInsets.only(bottom: 88),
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
