import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../../providers/app_provider.dart';
import '../../../providers/offline_sync_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/app_tokens.dart';
import '../../../config/feature_flags.dart';
import '../../../config/messaging_categories.dart';
import '../../../utils/app_browser_back.dart';
import '../../../utils/demo_time.dart';
import '../../../utils/layout_utils.dart';
import '../../../utils/messaging_helpers.dart';
import '../../../utils/tab_history_stack.dart';
import '../../../widgets/floating_bottom_nav_shell.dart';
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
  DateTime _calendarFocusDay = DemoTime.now();
  int _calendarFocusRequestId = 0;
  String? _pendingOpenThreadId;
  int _openThreadRequestId = 0;
  String? _pendingOpenCategory;
  int _openCategoryRequestId = 0;
  String? _pendingOpenExpenseId;
  int _openExpenseRequestId = 0;
  final GlobalKey<MessagingScreenState> _messagingKey = GlobalKey();
  final GlobalKey<FinanceScreenState> _financeScreenKey = GlobalKey();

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
        focusDay: _calendarFocusDay,
        focusRequestId: _calendarFocusRequestId,
        onScheduleRejected: () =>
            _openChatCategory(scheduleCategoryChannel),
      ),
      FinanceScreen(
        key: _financeScreenKey,
        openExpenseId: _pendingOpenExpenseId,
        openExpenseRequestId: _openExpenseRequestId,
      ),
      const DocumentsScreen(),
      if (FeatureFlags.showExportsTab) const ExportsScreen(),
    ];

    final railDestinations = <NavigationRailDestination>[
      NavigationRailDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard),
        label: Text(context.tr('Start')),
      ),
      NavigationRailDestination(
        icon: _ChatRailIcon(),
        selectedIcon: const Icon(Icons.chat_bubble),
        label: Text(context.tr('Czat')),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.calendar_month_outlined),
        selectedIcon: Icon(Icons.calendar_month),
        label: Text(context.tr('Kalendarz')),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.account_balance_wallet_outlined),
        selectedIcon: Icon(Icons.account_balance_wallet),
        label: Text(context.tr('Finanse')),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.folder_open_outlined),
        selectedIcon: Icon(Icons.folder_open),
        label: Text(context.tr('Dokumenty')),
      ),
      if (FeatureFlags.showExportsTab)
        NavigationRailDestination(
          icon: Icon(Icons.folder_special_outlined),
          selectedIcon: Icon(Icons.folder_special),
          label: Text(context.tr('Eksporty')),
        ),
    ];

    final bottomItems = <BottomNavigationBarItem>[
      BottomNavigationBarItem(
        icon: Icon(Icons.dashboard_outlined),
        activeIcon: Icon(Icons.dashboard),
        label: context.tr('Start'),
      ),
      BottomNavigationBarItem(
        icon: Stack(
          children: [
            const Icon(Icons.chat_bubble_outline),
            Positioned(
              right: 0,
              top: 0,
              child: Consumer2<MessagingProvider, AppProvider>(
                builder: (_, mp, ap, __) {
                  final userId = ap.currentUser?.id;
                  if (userId == null) {
                    return const SizedBox.shrink();
                  }
                  final unread = countUnreadThreadsForViewer(
                    mp.threads,
                    userId,
                  );
                  if (unread == 0) {
                    return const SizedBox.shrink();
                  }
                  return Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        activeIcon: const Icon(Icons.chat_bubble),
        label: context.tr('Czat'),
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.calendar_month_outlined),
        activeIcon: Icon(Icons.calendar_month),
        label: context.tr('Kalendarz'),
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.account_balance_wallet_outlined),
        activeIcon: Icon(Icons.account_balance_wallet),
        label: context.tr('Finanse'),
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.folder_open_outlined),
        activeIcon: Icon(Icons.folder_open),
        label: context.tr('Dokumenty'),
      ),
      if (FeatureFlags.showExportsTab)
        BottomNavigationBarItem(
          icon: Icon(Icons.folder_special_outlined),
          activeIcon: Icon(Icons.folder_special),
          label: context.tr('Eksporty'),
        ),
    ];

    final content = IndexedStack(
      index: _selectedIndex.clamp(0, screens.length - 1),
      children: screens,
    );

    // With extendBody the floating nav overlays the body — inflate bottom
    // padding so compose bars / scroll content clear the capsule.
    final phoneBody = MediaQuery(
      data: MediaQuery.of(context).copyWith(
        padding: MediaQuery.paddingOf(context).copyWith(
          bottom: FloatingBottomNavShell.contentBottomInset(context),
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
        extendBody: !useRail,
        body: useRail
            ? Row(
                children: [
                  NavigationRail(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _navigateToTab,
                    backgroundColor: Colors.white,
                    selectedIconTheme:
                        const IconThemeData(color: AppTints.tealFg),
                    unselectedIconTheme:
                        const IconThemeData(color: AppTheme.textHint),
                    selectedLabelTextStyle: const TextStyle(
                      color: AppTints.tealFg,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                    unselectedLabelTextStyle: const TextStyle(
                      color: AppTheme.textHint,
                      fontSize: 12.5,
                    ),
                    labelType: NavigationRailLabelType.all,
                    destinations: railDestinations,
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: content),
                ],
              )
            : phoneBody,
        bottomNavigationBar: useRail
            ? null
            : FloatingBottomNavShell(
                child: Theme(
                  data: Theme.of(context).copyWith(
                    splashColor: AppTints.tealBg,
                    highlightColor: AppTints.tealBg.withValues(alpha: 0.4),
                  ),
                  child: BottomNavigationBar(
                    currentIndex: _selectedIndex,
                    onTap: _navigateToTab,
                    type: BottomNavigationBarType.fixed,
                    backgroundColor: Colors.white,
                    selectedItemColor: AppTints.tealFg,
                    unselectedItemColor: AppTheme.textHint,
                    showSelectedLabels: false,
                    showUnselectedLabels: false,
                    selectedFontSize: 12.5,
                    unselectedFontSize: 12.5,
                    elevation: 0,
                    items: bottomItems,
                  ),
                ),
              ),
      ),
    );
  }
}

class _ChatRailIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(Icons.chat_bubble_outline),
        Positioned(
          right: -2,
          top: -2,
          child: Consumer2<MessagingProvider, AppProvider>(
            builder: (_, mp, ap, __) {
              final userId = ap.currentUser?.id;
              if (userId == null) {
                return const SizedBox.shrink();
              }
              final unread =
                  countUnreadThreadsForViewer(mp.threads, userId);
              if (unread == 0) {
                return const SizedBox.shrink();
              }
              return Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppTheme.errorColor,
                  shape: BoxShape.circle,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─── Dashboard Home ────────────────────────────────────────────────────────────


// ─── Subwidgets ────────────────────────────────────────────────────────────────
