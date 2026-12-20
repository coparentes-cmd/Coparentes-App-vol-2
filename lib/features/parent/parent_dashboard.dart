import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../../providers/app_provider.dart';
import '../../../providers/offline_sync_provider.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../config/feature_flags.dart';
import '../../../config/messaging_categories.dart';
import '../../../utils/app_browser_back.dart';
import '../../../utils/layout_utils.dart';
import '../../../utils/messaging_helpers.dart';
import '../../../utils/tab_history_stack.dart';
import '../../../widgets/floating_bottom_nav_shell.dart';
import '../../../widgets/parent_bottom_nav_bar.dart';
import '../../screens/messaging/messaging_screen.dart';
import '../../screens/calendar/calendar_screen.dart';
import '../../screens/finance/finance_screen.dart';
import '../../screens/exports/exports_screen.dart';
import '../../screens/documents/documents_screen.dart';
import 'widgets/dashboard_home.dart';
import 'package:coparentes/l10n/app_strings.dart';

class ParentDashboard extends StatefulWidget {
  const ParentDashboard({super.key});

  @override
  State<ParentDashboard> createState() => _ParentDashboardState();
}

class _ParentDashboardState extends State<ParentDashboard> {
  int _selectedIndex = 0;
  final TabHistoryStack _tabHistory = TabHistoryStack();
  /// Set only by [_openCalendarOnDay] (e.g. Start → day). Null = open grid only.
  DateTime? _calendarFocusDay;
  int _calendarFocusRequestId = 0;
  String? _pendingOpenThreadId;
  int _openThreadRequestId = 0;
  String? _pendingOpenCategory;
  int _openCategoryRequestId = 0;
  String? _pendingOpenExpenseId;
  int _openExpenseRequestId = 0;
  final GlobalKey<MessagingScreenState> _messagingKey = GlobalKey();
  final GlobalKey<FinanceScreenState> _financeScreenKey = GlobalKey();
  final GlobalKey<CalendarScreenState> _calendarKey = GlobalKey();

  void _navigateToTab(int index) {
    if (index == _selectedIndex) {
      return;
    }
    _tabHistory.push(_selectedIndex);
    markBrowserHistoryForward();
    setState(() => _selectedIndex = index);
    if (index == 1) {
      context.read<OfflineSyncProvider>().pollMessagingNow();
    }
    if (index == 0 || index == 3) {
      _refreshFinanceNow();
    }
  }

  void _openCalendarOnDay(DateTime day) {
    _calendarFocusDay = DateTime(day.year, day.month, day.day);
    _calendarFocusRequestId += 1;
    _navigateToTab(2);
  }

  void _openChatThread(String threadId) {
    _pendingOpenThreadId = threadId;
    _openThreadRequestId += 1;
    _pendingOpenCategory = null;
    _navigateToTab(1);
    context.read<OfflineSyncProvider>().pollMessagingNow();
  }

  void _openChatCategory(String category) {
    _pendingOpenCategory = category;
    _openCategoryRequestId += 1;
    _pendingOpenThreadId = null;
    _navigateToTab(1);
    context.read<OfflineSyncProvider>().pollMessagingNow();
  }

  void _openFinanceExpense(String expenseId) {
    _pendingOpenExpenseId = expenseId;
    _openExpenseRequestId += 1;
    _navigateToTab(3);
    _refreshFinanceNow();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _financeScreenKey.currentState?.openExpense(expenseId);
      });
    });
  }

  void _openMessagingTab() {
    _pendingOpenThreadId = null;
    _pendingOpenCategory = null;
    _navigateToTab(1);
    context.read<OfflineSyncProvider>().pollMessagingNow();
  }

  void _openFinanceTab() {
    _pendingOpenExpenseId = null;
    _navigateToTab(3);
    _refreshFinanceNow();
  }

  void _returnFromChatThread() {
    final previous = _tabHistory.pop() ?? 0;
    setState(() {
      _selectedIndex = previous;
      _pendingOpenThreadId = null;
      _pendingOpenCategory = null;
    });
  }

  bool _handleDashboardBack() {
    // Prefer in-app tab / sub-screen history over Navigator. On Flutter web,
    // canPop() is sometimes true for routes that do not match what the user sees,
    // which made Safari ← appear to do nothing.
    if (_selectedIndex == 1) {
      if (_messagingKey.currentState?.handleBack() ?? false) {
        return true;
      }
    }

    if (_selectedIndex == 2) {
      if (_calendarKey.currentState?.handleBack() ?? false) {
        return true;
      }
    }

    if (_selectedIndex == 3) {
      if (_financeScreenKey.currentState?.handleBack() ?? false) {
        return true;
      }
    }

    final previous = _tabHistory.pop();
    if (previous != null) {
      setState(() => _selectedIndex = previous);
      return true;
    }

    if (_selectedIndex != 0) {
      setState(() => _selectedIndex = 0);
      return true;
    }

    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return true;
    }

    return false;
  }

  bool _onBrowserBack() => _handleDashboardBack();

  bool get _canExitApp => _selectedIndex == 0 && _tabHistory.isEmpty;

  @override
  void initState() {
    super.initState();
    registerBrowserBackHandler(_onBrowserBack);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      markBrowserHistoryForward();
    });
  }

  @override
  void dispose() {
    unregisterBrowserBackHandler(_onBrowserBack);
    super.dispose();
  }

  void _refreshFinanceNow() {
    final app = context.read<AppProvider>();
    if (app.isDemoMode) {
      return;
    }
    unawaited(context.read<FinanceProvider>().load(silent: true));
    unawaited(context.read<OfflineSyncProvider>().pollFinanceNow());
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppProvider>().currentUser;
    final useRail = isExpandedBreakpoint(context);

    final screens = [
      DashboardHome(
        onOpenCalendarDay: _openCalendarOnDay,
        onOpenChatThread: _openChatThread,
        onOpenFinanceExpense: _openFinanceExpense,
        onOpenChatCategory: _openChatCategory,
        onOpenMessagingTab: _openMessagingTab,
        onOpenFinanceTab: _openFinanceTab,
      ),
      MessagingScreen(
        key: _messagingKey,
        isTabActive: _selectedIndex == 1,
        openThreadId: _pendingOpenThreadId,
        openThreadRequestId: _openThreadRequestId,
        openCategory: _pendingOpenCategory,
        openCategoryRequestId: _openCategoryRequestId,
        onReturnTab: _returnFromChatThread,
      ),
      CalendarScreen(
        key: _calendarKey,
        isTabActive: _selectedIndex == 2,
        focusDay: _calendarFocusDay,
        focusRequestId: _calendarFocusRequestId,
        onBack: () {
          final previous = _tabHistory.pop() ?? 0;
          setState(() => _selectedIndex = previous);
        },
        onScheduleRejected: () =>
            _openChatCategory(scheduleCategoryChannel),
      ),
      FinanceScreen(
        key: _financeScreenKey,
        isTabActive: _selectedIndex == 3,
        onBack: () {
          final previous = _tabHistory.pop() ?? 0;
          setState(() => _selectedIndex = previous);
        },
        openExpenseId: _pendingOpenExpenseId,
        openExpenseRequestId: _openExpenseRequestId,
      ),
      DocumentsScreen(
        isTabActive: _selectedIndex == 4,
        onBack: () {
          final previous = _tabHistory.pop() ?? 0;
          setState(() => _selectedIndex = previous);
        },
      ),
      if (FeatureFlags.showExportsTab) const ExportsScreen(),
    ];

    final railDestinations = <NavigationRailDestination>[
      NavigationRailDestination(
        icon: const Icon(Icons.dashboard_outlined),
        selectedIcon: const Icon(Icons.dashboard),
        label: Text(context.tr('Start')),
      ),
      NavigationRailDestination(
        icon: _ChatRailIcon(),
        selectedIcon: const Icon(Icons.chat_bubble),
        label: Text(context.tr('Czat')),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.calendar_month_outlined),
        selectedIcon: const Icon(Icons.calendar_month),
        label: Text(context.tr('Kalendarz')),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.account_balance_wallet_outlined),
        selectedIcon: const Icon(Icons.account_balance_wallet),
        label: Text(context.tr('Finanse')),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.folder_open_outlined),
        selectedIcon: const Icon(Icons.folder_open),
        label: Text(context.tr('Dokumenty')),
      ),
      if (FeatureFlags.showExportsTab)
        NavigationRailDestination(
          icon: const Icon(Icons.folder_special_outlined),
          selectedIcon: const Icon(Icons.folder_special),
          label: Text(context.tr('Eksporty')),
        ),
    ];

    final bottomDestinations = <ParentBottomNavDestination>[
      ParentBottomNavDestination(
        label: context.tr('Start'),
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard,
      ),
      ParentBottomNavDestination(
        label: context.tr('Czat'),
        icon: Icons.chat_bubble_outline,
        activeIcon: Icons.chat_bubble,
        badge: const _ChatUnreadBadge(size: 8),
      ),
      ParentBottomNavDestination(
        label: context.tr('Kalendarz'),
        icon: Icons.calendar_month_outlined,
        activeIcon: Icons.calendar_month,
      ),
      ParentBottomNavDestination(
        label: context.tr('Finanse'),
        icon: Icons.account_balance_wallet_outlined,
        activeIcon: Icons.account_balance_wallet,
      ),
      ParentBottomNavDestination(
        label: context.tr('Dokumenty'),
        icon: Icons.folder_open_outlined,
        activeIcon: Icons.folder_open,
      ),
      if (FeatureFlags.showExportsTab)
        ParentBottomNavDestination(
          label: context.tr('Eksporty'),
          icon: Icons.folder_special_outlined,
          activeIcon: Icons.folder_special,
        ),
    ];

    final content = IndexedStack(
      index: _selectedIndex.clamp(0, screens.length - 1),
      children: screens,
    );

    // Chat tab index 1 — hide floating nav while typing (WhatsApp-style:
    // compose sits on the keyboard, not above the tab bar).
    const chatTabIndex = 1;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final hideNavForChatKeyboard =
        !useRail && keyboardOpen && _selectedIndex == chatTabIndex;

    // With extendBody the floating nav overlays the body — inflate bottom
    // padding so compose bars / scroll content clear the capsule.
    final phoneBody = MediaQuery(
      data: MediaQuery.of(context).copyWith(
        padding: MediaQuery.paddingOf(context).copyWith(
          bottom: hideNavForChatKeyboard
              ? MediaQuery.paddingOf(context).bottom
              : FloatingBottomNavShell.contentBottomInset(context),
        ),
      ),
      child: content,
    );

    return PopScope(
      canPop: _canExitApp,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleDashboardBack();
        }
      },
      child: Scaffold(
        backgroundColor: BrandTokens.bg,
        extendBody: !useRail && !hideNavForChatKeyboard,
        body: useRail
            ? Row(
                children: [
                  NavigationRail(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _navigateToTab,
                    backgroundColor: BrandTokens.paper,
                    // Material 3 paints secondaryContainer behind the active
                    // icon. That token falls back to olive (= ink), so the
                    // selected menu icon sits on a near-black pill.
                    useIndicator: false,
                    selectedIconTheme: const IconThemeData(
                      color: BrandTokens.brand,
                    ),
                    unselectedIconTheme: const IconThemeData(
                      color: BrandTokens.muted,
                    ),
                    selectedLabelTextStyle: BrandText.tabActive.copyWith(
                      color: BrandTokens.brand,
                    ),
                    unselectedLabelTextStyle: BrandText.tab.copyWith(
                      color: BrandTokens.muted,
                    ),
                    labelType: NavigationRailLabelType.all,
                    destinations: railDestinations,
                  ),
                  const VerticalDivider(width: 1, color: BrandTokens.hair),
                  Expanded(child: content),
                ],
              )
            : phoneBody,
        bottomNavigationBar: useRail || hideNavForChatKeyboard
            ? null
            : FloatingBottomNavShell(
                child: ParentBottomNavBar(
                  currentIndex: _selectedIndex,
                  onTap: _navigateToTab,
                  destinations: bottomDestinations,
                ),
              ),
      ),
    );
  }
}

class _ChatUnreadBadge extends StatelessWidget {
  final double size;

  const _ChatUnreadBadge({required this.size});

  @override
  Widget build(BuildContext context) {
    return Consumer2<MessagingProvider, AppProvider>(
      builder: (_, mp, ap, __) {
        final userId = ap.currentUser?.id;
        if (userId == null) {
          return const SizedBox.shrink();
        }
        final unread = countUnreadThreadsForViewer(mp.threads, userId);
        if (unread == 0) {
          return const SizedBox.shrink();
        }
        // v7: koralowy kwadrat 8 px z miękkimi rogami (nie kółko).
        return ExcludeSemantics(
          child: SizedBox(
            width: size,
            height: size,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: BrandTokens.accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ChatRailIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(Icons.chat_bubble_outline),
        Positioned(
          right: -2,
          top: -2,
          child: _ChatUnreadBadge(size: 8),
          // bordered retired — v7 square uses BrandTokens.accent only
        ),
      ],
    );
  }
}

// ─── Dashboard Home ────────────────────────────────────────────────────────────


// ─── Subwidgets ────────────────────────────────────────────────────────────────
