import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../models/models.dart';
import '../../../providers/app_provider.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../widgets/brand_widgets.dart';
import '../../../utils/calendar_date_utils.dart';
import '../../../utils/demo_time.dart';
import '../../../utils/app_browser_back.dart';
import '../../../utils/tab_history_stack.dart';
import '../../../utils/messaging_helpers.dart';
import '../../../l10n/locale_policy.dart';
import '../../../widgets/floating_bottom_nav_shell.dart';
import '../../../widgets/parent_bottom_nav_bar.dart';
import '../../screens/calendar/calendar_screen.dart';
import '../../screens/messaging/messaging_screen.dart';
import 'screens/child_calendar_header.dart';
import 'widgets/child_todo_models.dart';
import 'widgets/child_puzzle.dart';
import 'widgets/child_stone_hints.dart';
import 'widgets/child_stone_palette.dart';
import 'widgets/child_destination_header.dart';
import 'widgets/child_parent_names.dart';
import 'package:coparentes/l10n/app_strings.dart';

/// Hub = 0, Plan = 1, Kalendarz = 2, Czat = 3, Lista = 4.
class ChildDashboard extends StatefulWidget {
  const ChildDashboard({super.key});

  @override
  State<ChildDashboard> createState() => _ChildDashboardState();
}

class _ChildDashboardState extends State<ChildDashboard> {
  static const int _hubIndex = 0;
  static const int _planIndex = 1;
  static const int _calendarIndex = 2;
  static const int _chatIndex = 3;
  static const int _listIndex = 4;

  int _selectedIndex = _hubIndex;
  final TabHistoryStack _tabHistory = TabHistoryStack();
  final GlobalKey<MessagingScreenState> _messagingKey = GlobalKey();
  final List<ChildTodoList> _lists = [];
  String? _activeListId;
  final TextEditingController _listItemController = TextEditingController();
  final FocusNode _listItemFocus = FocusNode();
  String? _loadedListUserId;
  /// Keep calendar/chat mounted after first visit (IndexedStack state), but
  /// avoid building TableCalendar until the stone is opened (demo-time edge).
  bool _calendarMounted = false;
  bool _chatMounted = false;

  ChildTodoList? get _activeList {
    if (_activeListId == null) {
      return null;
    }
    for (final list in _lists) {
      if (list.id == _activeListId) {
        return list;
      }
    }
    return null;
  }

  List<ChildListItem> get _listItems => _activeList?.items ?? const [];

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
    _listItemController.dispose();
    _listItemFocus.dispose();
    super.dispose();
  }

  bool _handleDashboardBack() {
    if (_selectedIndex == _chatIndex) {
      if (_messagingKey.currentState?.handleBack() ?? false) {
        return true;
      }
    }

    final previous = _tabHistory.pop();
    if (previous != null) {
      setState(() => _selectedIndex = previous);
      return true;
    }

    if (_selectedIndex != _hubIndex) {
      setState(() => _selectedIndex = _hubIndex);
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

  void _navigateToTab(int index) {
    if (index == _selectedIndex) {
      return;
    }
    _tabHistory.push(_selectedIndex);
    markBrowserHistoryForward();
    setState(() {
      if (index == _calendarIndex) _calendarMounted = true;
      if (index == _chatIndex) _chatMounted = true;
      _selectedIndex = index;
    });
  }

  void _backToStart() => _navigateToTab(_hubIndex);

  /// Bottom bar: Start / Czat / Kalendarz / Plan / Lista.
  static const List<int> _bottomNavTabIndexes = [
    _hubIndex,
    _chatIndex,
    _calendarIndex,
    _planIndex,
    _listIndex,
  ];

  int get _bottomNavIndex => _bottomNavTabIndexes.indexOf(_selectedIndex);

  void _onBottomNavTap(int navIndex) {
    if (navIndex < 0 || navIndex >= _bottomNavTabIndexes.length) {
      return;
    }
    _navigateToTab(_bottomNavTabIndexes[navIndex]);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppProvider>().currentUser;
    final firstName = ChildParentNames.greetingFirstName(user?.name);
    final userId = user?.id;
    if (userId != null && userId != _loadedListUserId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadLists(userId));
    }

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
      ),
      ParentBottomNavDestination(
        label: context.tr('Kalendarz'),
        icon: Icons.calendar_month_outlined,
        activeIcon: Icons.calendar_month,
      ),
      ParentBottomNavDestination(
        label: context.tr('Plan na dziś'),
        icon: Icons.today_outlined,
        activeIcon: Icons.today,
      ),
      ParentBottomNavDestination(
        label: context.tr('Lista'),
        icon: Icons.format_list_bulleted_outlined,
        activeIcon: Icons.format_list_bulleted,
      ),
    ];

    final content = IndexedStack(
      index: _selectedIndex,
      children: [
        _buildHub(context, firstName),
        _buildPlanScreen(context),
        _calendarMounted
            ? CalendarScreen(
                childHeaderBuilder:
                    (context, viewMode, onViewModeChanged) {
                  return ChildCalendarHeader(
                    viewMode: viewMode,
                    onViewModeChanged: onViewModeChanged,
                    onBackToStart: _backToStart,
                  );
                },
              )
            : const ColoredBox(color: BrandTokens.bg),
        _chatMounted
            ? _buildChatScreen(context)
            : const ColoredBox(color: BrandTokens.bg),
        _buildListTab(),
      ],
    );

    // Hub (stones) has no bottom bar — only destination screens do.
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final hideNavForChatKeyboard =
        keyboardOpen && _selectedIndex == _chatIndex;
    final showBottomNav =
        _selectedIndex != _hubIndex && !hideNavForChatKeyboard;

    // Inflate bottom padding only when the floating capsule is visible so
    // scroll / compose clear it (same contract as parent phone dashboard).
    final phoneBody = showBottomNav
        ? MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: MediaQuery.paddingOf(context).copyWith(
                bottom: FloatingBottomNavShell.contentBottomInset(context),
              ),
            ),
            child: content,
          )
        : content;

    return PopScope(
      canPop: _selectedIndex == _hubIndex && _tabHistory.isEmpty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleDashboardBack();
        }
      },
      child: Scaffold(
        backgroundColor: _selectedIndex == _hubIndex
            ? ChildStonePalette.hubGround
            : BrandTokens.bg,
        extendBody: showBottomNav,
        body: phoneBody,
        bottomNavigationBar: showBottomNav
            ? FloatingBottomNavShell(
                child: ParentBottomNavBar(
                  currentIndex: _bottomNavIndex,
                  onTap: _onBottomNavTap,
                  destinations: bottomDestinations,
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildChatScreen(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChildDestinationHeader(
          background: ChildStonePalette.chatFill,
          foreground: ChildStonePalette.chatText,
          title: context.tr('Czat'),
          onBackToStart: _backToStart,
        ),
        Expanded(
          child: MessagingScreen(
            key: _messagingKey,
            familyOnly: true,
            isTabActive: _selectedIndex == _chatIndex,
          ),
        ),
      ],
    );
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(context.tr('Zmień profil')),
        content: Text(
          context.tr('Czy chcesz wrócić do ekranu wyboru profilu?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('Nie')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AppProvider>().logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: BrandTokens.action,
              foregroundColor: BrandTokens.actionFg,
              shape: RoundedRectangleBorder(borderRadius: BrandTokens.buttonBorderRadius),
              ),
            child: Text(context.tr('Tak, zmień')),
          ),
        ],
      ),
    );
  }

  Widget _buildHub(BuildContext context, String firstName) {
    final now = DemoTime.now();
    final locale = dateFormattingLocale(Localizations.localeOf(context));
    final calendar = context.watch<CalendarProvider>();
    final messaging = context.watch<MessagingProvider>();
    final workspace = context.watch<AppProvider>().currentWorkspace;
    final userId = context.watch<AppProvider>().currentUser?.id;
    final slots = calendar.getSlotsForDay(now);
    final eventsToday = calendar.getEventsForDay(now);
    final slot = slots.isNotEmpty ? slots.first : null;
    final sleepLine = ChildStoneHints.sleepAtParent(
      slot?.custodian,
      workspace: workspace,
    );

    final dateLabel = DateFormat('EEEE d.MM', locale)
        .format(now)
        .toUpperCase();

    final allEvents = <CalendarEvent>[
      ...calendar.events,
    ];
    final planHint = ChildStoneHints.planAffairs(eventsToday.length);
    final calendarHint = ChildStoneHints.calendarNext(
      allEvents,
      now,
      locale: locale,
    );
    final unread = userId == null
        ? 0
        : countUnreadMessagesForViewer(messaging.threads, userId);
    final chatHint = ChildStoneHints.chatUnread(unread);
    final unchecked = _listItems.where((i) => !i.checked).length;
    final listHint = ChildStoneHints.listOpenItems(unchecked);

    final greeting = firstName.isEmpty
        ? '${context.tr('Cześć')}!'
        : '${context.tr('Cześć')}, $firstName!';

    return ColoredBox(
      color: ChildStonePalette.hubGround,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 4, 0),
              child: Row(
                children: [
                  const BrandLogoTile(
                    tileColor: BrandTokens.card,
                    size: 36,
                    padding: 5,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        dateLabel,
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: BrandText.sans,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: BrandTokens.ink,
                          fontVariations: const [
                            FontVariation('wght', 600),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: context.tr('Zmień profil'),
                    onPressed: () => _showExitDialog(context),
                    icon: const Icon(
                      Icons.settings,
                      color: BrandTokens.ink,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: BrandTokens.tap,
                      minHeight: BrandTokens.tap,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      greeting,
                      style: TextStyle(
                        fontFamily: BrandText.sans,
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1.2,
                        color: BrandTokens.ink,
                        height: 1.05,
                        fontVariations: const [
                          FontVariation('wght', 700),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.tr(sleepLine),
                    style: TextStyle(
                      fontFamily: BrandText.sans,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: BrandTokens.ink,
                      fontVariations: const [
                        FontVariation('wght', 600),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: LayoutBuilder(
                    builder: (context, area) {
                      // Cascade: Czat (coral) top-right, Kalendarz left,
                      // Plan (peach) mid-right, Lista bottom-left.
                      // Paint back→front so upper pieces win hit-tests.
                      final h = area.maxHeight;
                      final w = area.maxWidth;
                      final piece = math.min(
                        (w * 0.86).clamp(220.0, 340.0),
                        h / 2.50,
                      );
                      // Coral nestled under greeting; small right inset keeps knobs in frame.
                      final topChat = -36.0;
                      final topCalendar = piece * 0.42;
                      final topPlan = piece * 1.05;

                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: 2,
                            bottom: 0,
                            child: Transform.rotate(
                              angle: -4 * math.pi / 180,
                              child: ChildPuzzle(
                                label: context.tr('Lista'),
                                hint: listHint,
                                fill: ChildStonePalette.listFill,
                                gradientTop: ChildStonePalette.listTop,
                                shadowTint: ChildStonePalette.listShadow,
                                textColor: ChildStonePalette.listText,
                                size: piece,
                                top: PuzzleEdge.blank,
                                right: PuzzleEdge.tab,
                                bottom: PuzzleEdge.tab,
                                left: PuzzleEdge.tab,
                                semanticsLabel: listHint.isEmpty
                                    ? '${context.tr('Lista')}, ${context.tr('przycisk')}'
                                    : '${context.tr('Lista')}, $listHint, ${context.tr('przycisk')}',
                                onTap: () => _navigateToTab(_listIndex),
                              ),
                            ),
                          ),
                          Positioned(
                            top: topCalendar,
                            left: 2,
                            child: Transform.rotate(
                              angle: -5 * math.pi / 180,
                              child: ChildPuzzle(
                                label: context.tr('Kalendarz'),
                                hint: calendarHint,
                                fill: ChildStonePalette.calendarFill,
                                gradientTop: ChildStonePalette.calendarTop,
                                shadowTint: ChildStonePalette.calendarShadow,
                                textColor: ChildStonePalette.calendarText,
                                size: piece,
                                // „Kalendarz” sits left of the piece; nudge right, keep one line.
                                labelDx: piece * 0.055,
                                labelMaxLines: 1,
                                top: PuzzleEdge.blank,
                                right: PuzzleEdge.blank,
                                bottom: PuzzleEdge.tab,
                                left: PuzzleEdge.blank,
                                semanticsLabel: calendarHint.isEmpty
                                    ? '${context.tr('Kalendarz')}, ${context.tr('przycisk')}'
                                    : '${context.tr('Kalendarz')}, $calendarHint, ${context.tr('przycisk')}',
                                onTap: () =>
                                    _navigateToTab(_calendarIndex),
                              ),
                            ),
                          ),
                          // Mid-right: Plan (peach).
                          Positioned(
                            top: topPlan,
                            right: 2,
                            child: Transform.rotate(
                              angle: 4 * math.pi / 180,
                              child: ChildPuzzle(
                                label: context.tr('Plan na dziś'),
                                hint: planHint,
                                fill: ChildStonePalette.planFill,
                                gradientTop: ChildStonePalette.planTop,
                                shadowTint: ChildStonePalette.planShadow,
                                textColor: ChildStonePalette.planText,
                                size: piece,
                                top: PuzzleEdge.blank,
                                right: PuzzleEdge.blank,
                                bottom: PuzzleEdge.blank,
                                left: PuzzleEdge.tab,
                                semanticsLabel:
                                    '${context.tr('Plan na dziś')}, $planHint, ${context.tr('przycisk')}',
                                onTap: () => _navigateToTab(_planIndex),
                              ),
                            ),
                          ),
                          // Top-right: Czat (coral) — last = wins hits.
                          Positioned(
                            top: topChat,
                            right: 4,
                            child: Transform.rotate(
                              angle: 6 * math.pi / 180,
                              child: ChildPuzzle(
                                label: context.tr('Czat'),
                                hint: chatHint,
                                fill: ChildStonePalette.chatFill,
                                gradientTop: ChildStonePalette.chatTop,
                                shadowTint: ChildStonePalette.chatShadow,
                                textColor: ChildStonePalette.chatText,
                                size: piece,
                                top: PuzzleEdge.tab,
                                right: PuzzleEdge.tab,
                                bottom: PuzzleEdge.tab,
                                left: PuzzleEdge.blank,
                                semanticsLabel: chatHint.isEmpty
                                    ? '${context.tr('Czat')}, ${context.tr('przycisk')}'
                                    : '${context.tr('Czat')}, $chatHint, ${context.tr('przycisk')}',
                                onTap: () => _navigateToTab(_chatIndex),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanScreen(BuildContext context) {
    final now = DemoTime.now();
    final locale = dateFormattingLocale(Localizations.localeOf(context));
    final calendar = context.watch<CalendarProvider>();
    final workspace = context.watch<AppProvider>().currentWorkspace;
    final slots = calendar.getSlotsForDay(now);
    final events = calendar.getEventsForDay(now);
    final slot = slots.isNotEmpty ? slots.first : null;
    final sleepLine = ChildParentNames.sleepAtLine(workspace, slot?.custodian);
    final handoverHint = _handoverHint(slots, now, workspace);
    final dayLabel = DateFormat('EEEE d.MM', locale)
        .format(now)
        .toUpperCase();

    return Scaffold(
      backgroundColor: BrandTokens.bg,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChildDestinationHeader(
            background: ChildStonePalette.planFill,
            foreground: ChildStonePalette.planText,
            eyebrow: dayLabel,
            title: context.tr('Plan na dziś'),
            subtitle: context.tr(sleepLine),
            onBackToStart: _backToStart,
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: _buildTodayPlanSection(
                  events: events,
                  handoverHint: handoverHint,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayPlanSection({
    required List<CalendarEvent> events,
    required String? handoverHint,
  }) {
    final sortedEvents = List<CalendarEvent>.from(events)
      ..sort((a, b) => compareEventTimes(a.startDate, b.startDate));

    if (sortedEvents.isEmpty && handoverHint == null) {
      return Text(
        context.tr(
          'Brak planu na dziś — rodzice mogą dodać coś w kalendarzu.',
        ),
        style: BrandTextChild.body.copyWith(color: BrandTokens.ink),
      );
    }

    final children = <Widget>[];
    for (var i = 0; i < sortedEvents.length; i++) {
      final event = sortedEvents[i];
      final timeLabel = formatEventTimeLabel(event.startDate);
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (timeLabel != null)
                Text(
                  timeLabel,
                  style: BrandTextChild.bodyStrong.copyWith(
                    color: BrandTokens.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              Text(
                event.title,
                style: BrandTextChild.bodyStrong.copyWith(
                  color: BrandTokens.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (event.location != null && event.location!.isNotEmpty)
                Text(
                  event.location!,
                  style: BrandTextChild.small.copyWith(color: BrandTokens.muted),
                ),
            ],
          ),
        ),
      );
      if (i < sortedEvents.length - 1 || handoverHint != null) {
        children.add(
          const Divider(height: 1, thickness: 1, color: BrandTokens.olive),
        );
      }
    }

    if (handoverHint != null) {
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            handoverHint,
            style: BrandTextChild.body.copyWith(color: BrandTokens.ink),
          ),
        ),
      );
      children.add(
        const Divider(height: 2, thickness: 2, color: BrandTokens.action),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  Widget _buildListTab() {
    final activeList = _activeList;

    return Scaffold(
      backgroundColor: BrandTokens.bg,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChildDestinationHeader(
            background: ChildStonePalette.listFill,
            foreground: ChildStonePalette.listText,
            eyebrow: context.tr('MOJE LISTY'),
            title: context.tr('Lista'),
            onBackToStart: _backToStart,
            belowTitle: _buildListMenuButton(),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _listItemController,
                            focusNode: _listItemFocus,
                            textInputAction: TextInputAction.done,
                            style: BrandTextChild.body.copyWith(
                              color: BrandTokens.ink,
                              fontSize: 17,
                              height: 1.4,
                            ),
                            decoration: InputDecoration(
                              hintText: context.tr('Dodaj coś do listy'),
                              hintStyle: BrandTextChild.body.copyWith(
                                color: BrandTokens.muted,
                                fontSize: 17,
                              ),
                              enabledBorder: const UnderlineInputBorder(
                                borderSide: BorderSide(color: BrandTokens.olive),
                              ),
                              focusedBorder: const UnderlineInputBorder(
                                borderSide: BorderSide(
                                  color: BrandTokens.acqua,
                                  width: 1.5,
                                ),
                              ),
                              border: const UnderlineInputBorder(),
                              isDense: true,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onSubmitted: _addListItem,
                          ),
                        ),
                        const SizedBox(width: 12),
                        TextButton(
                          onPressed: () =>
                              _addListItem(_listItemController.text),
                          style: TextButton.styleFrom(
                            foregroundColor: BrandTokens.acqua,
                            minimumSize:
                                const Size(BrandTokens.tap, BrandTokens.tap),
                            shape: RoundedRectangleBorder(
                              borderRadius: BrandTokens.buttonBorderRadius,
                            ),
                          ),
                          child: Text(
                            context.tr('Dodaj'),
                            style: BrandTextChild.bodyStrong.copyWith(
                              color: BrandTokens.acqua,
                              fontSize: 17,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _listItems.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Text(
                                context.tr('Wpisz coś powyżej.'),
                                textAlign: TextAlign.center,
                                style: BrandTextChild.body
                                    .copyWith(color: BrandTokens.muted),
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                            itemCount: _listItems.length,
                            separatorBuilder: (_, __) => const Divider(
                              height: 1,
                              thickness: 1,
                              color: BrandTokens.olive,
                            ),
                            itemBuilder: (context, index) {
                              final item = _listItems[index];
                              return Dismissible(
                                key: ValueKey('${activeList?.id}_${item.id}'),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  color: BrandTokens.action
                                      .withValues(alpha: 0.85),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: BrandTokens.creamLight,
                                  ),
                                ),
                                onDismissed: (_) => _removeListItem(index),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: BrandTokens.tap,
                                  ),
                                  child: Row(
                                    children: [
                                      _ListCheckbox(
                                        checked: item.checked,
                                        onChanged: (value) =>
                                            _toggleListItem(index, value),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Semantics(
                                          label: item.checked
                                              ? '${item.text}, ${context.tr('zrobione')}'
                                              : item.text,
                                          child: Text(
                                            item.text,
                                            style:
                                                BrandTextChild.body.copyWith(
                                              fontSize: 17,
                                              height: 1.4,
                                              color: item.checked
                                                  ? BrandTokens.muted
                                                  : BrandTokens.ink,
                                              decoration: item.checked
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: context.tr('Edytuj'),
                                        icon:
                                            const Icon(Icons.edit_outlined),
                                        color: BrandTokens.acqua,
                                        onPressed: () =>
                                            _editListItem(index),
                                      ),
                                      IconButton(
                                        tooltip: context.tr('Usuń'),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                        ),
                                        color: BrandTokens.acqua,
                                        onPressed: () =>
                                            _removeListItem(index),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Text(
                      context.tr('Lista jest tylko Twoja.'),
                      style: BrandTextChild.small
                          .copyWith(color: BrandTokens.muted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Current list name + hamburger; lists open only after tap (not always on screen).
  Widget _buildListMenuButton() {
    final title = _activeList?.title ?? context.tr('Moja lista');
    // Dark peach = Plan stone shadow (palette), on Lista header green.
    const peach = ChildStonePalette.planShadow;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openListMenu,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: BrandTokens.tap),
          child: Row(
            children: [
              const Icon(
                Icons.menu,
                color: peach,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BrandTextChild.bodyStrong.copyWith(
                    color: peach,
                    fontSize: 17,
                  ),
                ),
              ),
              const Icon(
                Icons.expand_more,
                color: peach,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openListMenu() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: BrandTokens.bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Text(
                    context.tr('Moje listy'),
                    style: BrandTextChild.bodyStrong.copyWith(
                      color: BrandTokens.ink,
                      fontSize: 17,
                    ),
                  ),
                ),
                ListTile(
                  minVerticalPadding: 12,
                  leading: const Icon(Icons.add, color: BrandTokens.acqua),
                  title: Text(
                    context.tr('+ Nowa'),
                    style: BrandTextChild.body.copyWith(
                      color: BrandTokens.acqua,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showNewListDialog();
                  },
                ),
                for (final list in _lists)
                  ListTile(
                    minVerticalPadding: 12,
                    selected: list.id == _activeListId,
                    selectedTileColor: BrandTokens.parentBSoft,
                    title: Text(
                      list.title,
                      style: BrandTextChild.body.copyWith(
                        color: BrandTokens.ink,
                        fontSize: 17,
                        fontWeight: list.id == _activeListId
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _switchList(list.id);
                    },
                    trailing: IconButton(
                      tooltip: context.tr('Usuń listę'),
                      icon: const Icon(Icons.delete_outline),
                      color: BrandTokens.muted,
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _confirmDeleteList(list);
                      },
                    ),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDeleteList(ChildTodoList list) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('Usuń listę')),
        content: Text(
          context.tr('Usunąć listę „{title}”?').replaceAll('{title}', list.title),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('Anuluj')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: BrandTokens.error,
              foregroundColor: BrandTokens.onBrand,
              shape: RoundedRectangleBorder(borderRadius: BrandTokens.buttonBorderRadius),
              ),
            child: Text(context.tr('Usuń')),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }
    _deleteList(list.id);
  }

  void _deleteList(String listId) {
    setState(() {
      _lists.removeWhere((entry) => entry.id == listId);
      if (_lists.isEmpty) {
        final fallback = ChildTodoList(
          id: 'list_default',
          title: 'Moja lista',
        );
        _lists.add(fallback);
        _activeListId = fallback.id;
      } else if (_activeListId == listId) {
        _activeListId = _lists.first.id;
      }
      _listItemController.clear();
    });
    _persistLists();
  }

  Future<void> _showNewListDialog() async {
    // Controller lives in dialog State — disposing here crashed the route
    // exit animation (TextEditingController used after dispose → red screen).
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _ChildTextPromptDialog(
        title: context.tr('Nowa lista'),
        labelText: context.tr('Tytuł listy'),
        hintText: context.tr('np. Szkoła, Zakupy, Na wakacje'),
        confirmLabel: context.tr('Utwórz'),
        cancelLabel: context.tr('Anuluj'),
        textCapitalization: TextCapitalization.sentences,
        confirmBackground: BrandTokens.acqua,
        confirmForeground: BrandTokens.onColor,
      ),
    );

    if (title == null || !mounted) {
      return;
    }

    final trimmed = title.trim();
    _createNewList(trimmed.isEmpty ? 'Lista ${_lists.length + 1}' : trimmed);
  }

  void _createNewList(String title) {
    final list = ChildTodoList(
      id: 'list_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
    );

    setState(() {
      // Newest lists sit directly under "+ Nowa" in the hamburger.
      _lists.insert(0, list);
      _activeListId = list.id;
      _listItemController.clear();
    });
    _persistLists();
    _listItemFocus.requestFocus();
  }

  void _switchList(String listId) {
    if (_activeListId == listId) {
      return;
    }

    setState(() {
      _activeListId = listId;
      _listItemController.clear();
    });
  }

  Future<void> _loadLists(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final listsRaw = prefs.getString('child_lists_$userId');
    if (!mounted) {
      return;
    }

    setState(() {
      _lists.clear();
      if (listsRaw != null && listsRaw.isNotEmpty) {
        final decoded = jsonDecode(listsRaw) as List<dynamic>;
        _lists.addAll(
          decoded.map(
            (entry) => ChildTodoList.fromJson(
              Map<String, dynamic>.from(entry as Map),
            ),
          ),
        );
      } else {
        final legacyRaw = prefs.getString('child_list_$userId');
        if (legacyRaw != null && legacyRaw.isNotEmpty) {
          final decoded = jsonDecode(legacyRaw) as List<dynamic>;
          _lists.add(
            ChildTodoList(
              id: 'list_default',
              title: 'Moja lista',
              items: decoded
                  .map(
                    (entry) => ChildListItem.fromJson(
                      Map<String, dynamic>.from(entry as Map),
                    ),
                  )
                  .toList(),
            ),
          );
        } else {
          _lists.add(
            ChildTodoList(
              id: 'list_default',
              title: 'Moja lista',
            ),
          );
        }
      }

      _activeListId = _lists.isNotEmpty ? _lists.first.id : null;
      _loadedListUserId = userId;
    });

    if (listsRaw == null && prefs.getString('child_list_$userId') != null) {
      await _persistLists();
    }
  }

  Future<void> _persistLists() async {
    final userId = context.read<AppProvider>().currentUser?.id;
    if (userId == null) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'child_lists_$userId',
      jsonEncode(_lists.map((list) => list.toJson()).toList()),
    );
  }

  void _addListItem(String value) {
    final activeList = _activeList;
    if (activeList == null) {
      return;
    }

    final text = value.trim();
    if (text.isEmpty) {
      return;
    }

    setState(() {
      activeList.items.insert(
        0,
        ChildListItem(
          id: 'item_${DateTime.now().microsecondsSinceEpoch}',
          text: text,
        ),
      );
      _listItemController.clear();
    });
    _persistLists();
    _listItemFocus.requestFocus();
  }

  void _toggleListItem(int index, bool checked) {
    setState(() => _listItems[index].checked = checked);
    _persistLists();
  }

  Future<void> _editListItem(int index) async {
    if (index < 0 || index >= _listItems.length) {
      return;
    }

    final item = _listItems[index];
    final text = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _ChildTextPromptDialog(
        title: context.tr('Edytuj element'),
        hintText: context.tr('Treść elementu'),
        confirmLabel: context.tr('Zapisz'),
        cancelLabel: context.tr('Anuluj'),
        initialText: item.text,
        confirmBackground: BrandTokens.acqua,
        useFilledConfirm: true,
      ),
    );

    if (text == null || !mounted) {
      return;
    }
    final trimmed = text.trim();
    if (trimmed.isEmpty || trimmed == item.text) {
      return;
    }
    if (index >= _listItems.length || _listItems[index].id != item.id) {
      return;
    }

    setState(() => _listItems[index].text = trimmed);
    await _persistLists();
  }

  void _removeListItem(int index) {
    final activeList = _activeList;
    if (activeList == null) {
      return;
    }

    setState(() => activeList.items.removeAt(index));
    _persistLists();
  }

  String? _handoverHint(
    List<CustodySlot> slots,
    DateTime day,
    Workspace? workspace,
  ) {
    final slot = slots.isNotEmpty ? slots.first : null;
    if (slot?.handoverTime != null && slot!.handoverTime!.isNotEmpty) {
      final location = slot.handoverLocation;
      if (location != null && location.isNotEmpty) {
        return 'Przekazanie o ${slot.handoverTime} — $location';
      }
      return 'Przekazanie o ${slot.handoverTime}';
    }

    final tomorrow = day.add(const Duration(days: 1));
    final tomorrowSlots =
        context.read<CalendarProvider>().getSlotsForDay(tomorrow);
    if (tomorrowSlots.isEmpty || slot == null) {
      return null;
    }

    final tomorrowSlot = tomorrowSlots.first;
    if (tomorrowSlot.custodian == slot.custodian) {
      return null;
    }

    final nextParent =
        ChildParentNames.custodianAtLabel(workspace, tomorrowSlot.custodian);
    return 'Jutro: $nextParent';
  }
}

class _ListCheckbox extends StatelessWidget {
  final bool checked;
  final ValueChanged<bool> onChanged;

  const _ListCheckbox({
    required this.checked,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!checked),
      child: SizedBox(
        width: BrandTokens.tap,
        height: BrandTokens.tap,
        child: Center(
          child: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: checked ? BrandTokens.olive : Colors.transparent,
              border: Border.all(color: BrandTokens.olive, width: 1.5),
            ),
            child: checked
                ? const Icon(
                    Icons.check,
                    size: 16,
                    color: BrandTokens.creamLight,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// Owns its [TextEditingController] so dispose happens with the route, not
/// while the dialog exit animation still rebuilds the [TextField].
class _ChildTextPromptDialog extends StatefulWidget {
  const _ChildTextPromptDialog({
    required this.title,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.confirmBackground,
    this.labelText,
    this.hintText,
    this.initialText = '',
    this.textCapitalization = TextCapitalization.none,
    this.confirmForeground,
    this.useFilledConfirm = false,
  });

  final String title;
  final String? labelText;
  final String? hintText;
  final String confirmLabel;
  final String cancelLabel;
  final String initialText;
  final TextCapitalization textCapitalization;
  final Color confirmBackground;
  final Color? confirmForeground;
  final bool useFilledConfirm;

  @override
  State<_ChildTextPromptDialog> createState() => _ChildTextPromptDialogState();
}

class _ChildTextPromptDialogState extends State<_ChildTextPromptDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _controller.text);

  @override
  Widget build(BuildContext context) {
    final confirm = widget.useFilledConfirm
        ? FilledButton(
            onPressed: _submit,
            style: FilledButton.styleFrom(backgroundColor: widget.confirmBackground,
              foregroundColor: widget.confirmForeground,
              shape: RoundedRectangleBorder(borderRadius: BrandTokens.buttonBorderRadius),
              ),
            child: Text(widget.confirmLabel),
          )
        : ElevatedButton(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(backgroundColor: widget.confirmBackground,
              foregroundColor: widget.confirmForeground,
              shape: RoundedRectangleBorder(borderRadius: BrandTokens.buttonBorderRadius),
              ),
            child: Text(widget.confirmLabel),
          );

    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: widget.textCapitalization,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: widget.labelText,
          hintText: widget.hintText,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(widget.cancelLabel),
        ),
        confirm,
      ],
    );
  }
}
