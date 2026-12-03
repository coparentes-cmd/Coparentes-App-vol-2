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
import '../../screens/calendar/calendar_screen.dart';
import '../../screens/messaging/messaging_screen.dart';
import 'screens/child_calendar_header.dart';
import 'widgets/child_todo_models.dart';
import 'widgets/child_stone.dart';
import 'widgets/child_stone_hints.dart';
import 'widgets/child_stone_palette.dart';
import 'widgets/plush_fur.dart';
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

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppProvider>().currentUser;
    final firstName = ChildParentNames.greetingFirstName(user?.name);
    final userId = user?.id;
    if (userId != null && userId != _loadedListUserId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadLists(userId));
    }

    return PopScope(
      canPop: _selectedIndex == _hubIndex && _tabHistory.isEmpty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleDashboardBack();
        }
      },
      child: Scaffold(
        backgroundColor: BrandTokens.olive,
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            _buildHub(context, firstName),
            _buildPlanScreen(context),
            _calendarMounted
                ? CalendarScreen(
                    childHeaderBuilder: (context, viewMode, onViewModeChanged) {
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
        ),
      ),
    );
  }

  Widget _buildChatScreen(BuildContext context) {
    final workspace = context.watch<AppProvider>().currentWorkspace;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChildDestinationHeader(
          background: ChildStonePalette.chatFill,
          foreground: ChildStonePalette.chatText,
          eyebrow: ChildParentNames.chatEyebrow(workspace),
          title: context.tr('Czat'),
          subtitle: context.tr('Piszesz do obojga rodziców naraz.'),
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
            style: ElevatedButton.styleFrom(
              backgroundColor: BrandTokens.action,
              foregroundColor: BrandTokens.actionFg,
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

    final dateLabel = DateFormat('EEEE d.MM', locale).format(now).toUpperCase();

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

    return Stack(
      fit: StackFit.expand,
      children: [
        const PlushBackground(color: ChildStonePalette.plushGround),
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 300,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    ChildStonePalette.grassOverlay,
                    Color(0x00181A0C),
                  ],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Size & placement per Kinga's stone guidelines (3 Dec 2026):
              // --stone-w: clamp(228px, 74vw, 286px); height = 0.39 × width;
              // area: min(100%, 420px) × clamp(510px, 61svh, 600px).
              final screen = MediaQuery.sizeOf(context);
              final stoneW = (screen.width * 0.74).clamp(228.0, 286.0);
              final areaW = math.min(constraints.maxWidth, 420.0);
              final areaH = (screen.height * 0.61).clamp(510.0, 600.0);
              final calendarTop =
                  (areaH * 0.20).clamp(stoneW * 0.32, stoneW * 0.42);
              final chatTop =
                  (areaH * 0.40).clamp(stoneW * 0.64, stoneW * 0.84);
              final listTop =
                  (areaH * 0.63).clamp(stoneW * 1.008, stoneW * 1.323);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 4, 0),
                    child: Row(
                      children: [
                        // Dark grass ground → logo tile (T3 / book §2), not cream pill.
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
                                color: BrandTokens.creamLight,
                                fontVariations: const [
                                  FontVariation('wght', 600),
                                ],
                                shadows: [
                                  Shadow(
                                    offset: const Offset(0, 1),
                                    blurRadius: 6,
                                    color:
                                        BrandTokens.ink.withValues(alpha: 0.5),
                                  ),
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
                            color: BrandTokens.creamLight,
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
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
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
                              color: BrandTokens.creamLight,
                              height: 1.05,
                              fontVariations: const [
                                FontVariation('wght', 700),
                              ],
                              shadows: [
                                Shadow(
                                  offset: const Offset(0, 2),
                                  blurRadius: 10,
                                  color: BrandTokens.ink.withValues(alpha: 0.5),
                                ),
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
                            color: BrandTokens.creamLight,
                            fontVariations: const [
                              FontVariation('wght', 600),
                            ],
                            shadows: [
                              Shadow(
                                offset: const Offset(0, 1),
                                blurRadius: 6,
                                color: BrandTokens.ink.withValues(alpha: 0.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(top: 22, bottom: 24),
                      child: Center(
                        child: SizedBox(
                          width: areaW,
                          height: areaH,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned(
                                top: 4,
                                right: 2,
                                child: ChildStone(
                                  label: context.tr('Plan na dziś'),
                                  hint: planHint,
                                  fill: ChildStonePalette.planFill,
                                  gradientTop: ChildStonePalette.planTop,
                                  shadowTint: ChildStonePalette.planShadow,
                                  textColor: ChildStonePalette.planText,
                                  rotationDegrees: 2,
                                  width: stoneW,
                                  heightFactor: 0.39,
                                  semanticsLabel:
                                      '${context.tr('Plan na dziś')}, $planHint, ${context.tr('przycisk')}',
                                  onTap: () => _navigateToTab(_planIndex),
                                ),
                              ),
                              Positioned(
                                top: calendarTop,
                                left: 2,
                                child: ChildStone(
                                  label: context.tr('Kalendarz'),
                                  hint: calendarHint,
                                  fill: ChildStonePalette.calendarFill,
                                  gradientTop: ChildStonePalette.calendarTop,
                                  shadowTint: ChildStonePalette.calendarShadow,
                                  textColor: ChildStonePalette.calendarText,
                                  rotationDegrees: -2.5,
                                  width: stoneW,
                                  heightFactor: 0.39,
                                  semanticsLabel: calendarHint.isEmpty
                                      ? '${context.tr('Kalendarz')}, ${context.tr('przycisk')}'
                                      : '${context.tr('Kalendarz')}, $calendarHint, ${context.tr('przycisk')}',
                                  onTap: () => _navigateToTab(_calendarIndex),
                                ),
                              ),
                              Positioned(
                                top: chatTop,
                                right: 2,
                                child: ChildStone(
                                  label: context.tr('Czat'),
                                  hint: chatHint,
                                  fill: ChildStonePalette.chatFill,
                                  gradientTop: ChildStonePalette.chatTop,
                                  shadowTint: ChildStonePalette.chatShadow,
                                  textColor: ChildStonePalette.chatText,
                                  rotationDegrees: 1.5,
                                  width: stoneW,
                                  heightFactor: 0.39,
                                  semanticsLabel: chatHint.isEmpty
                                      ? '${context.tr('Czat')}, ${context.tr('przycisk')}'
                                      : '${context.tr('Czat')}, $chatHint, ${context.tr('przycisk')}',
                                  onTap: () => _navigateToTab(_chatIndex),
                                ),
                              ),
                              Positioned(
                                top: listTop,
                                right: 2,
                                child: ChildStone(
                                  label: context.tr('Lista'),
                                  hint: listHint,
                                  fill: ChildStonePalette.listFill,
                                  gradientTop: ChildStonePalette.listTop,
                                  shadowTint: ChildStonePalette.listShadow,
                                  textColor: ChildStonePalette.listText,
                                  rotationDegrees: -1.5,
                                  width: stoneW,
                                  heightFactor: 0.39,
                                  semanticsLabel: listHint.isEmpty
                                      ? '${context.tr('Lista')}, ${context.tr('przycisk')}'
                                      : '${context.tr('Lista')}, $listHint, ${context.tr('przycisk')}',
                                  onTap: () => _navigateToTab(_listIndex),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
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
    final dayLabel = DateFormat('EEEE d.MM', locale).format(now).toUpperCase();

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
                  style:
                      BrandTextChild.small.copyWith(color: BrandTokens.muted),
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
            belowTitle: _buildListTabs(),
          ),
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
                    style: BrandTextChild.body.copyWith(color: BrandTokens.ink),
                    decoration: InputDecoration(
                      hintText: context.tr('Dodaj coś do listy'),
                      hintStyle: BrandTextChild.body
                          .copyWith(color: BrandTokens.muted),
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
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onSubmitted: _addListItem,
                  ),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: () => _addListItem(_listItemController.text),
                  style: TextButton.styleFrom(
                    foregroundColor: BrandTokens.acqua,
                    minimumSize: const Size(BrandTokens.tap, BrandTokens.tap),
                  ),
                  child: Text(
                    context.tr('Dodaj'),
                    style: BrandTextChild.bodyStrong.copyWith(
                      color: BrandTokens.acqua,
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
                          color: BrandTokens.action.withValues(alpha: 0.85),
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
                                    style: BrandTextChild.body.copyWith(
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
                                icon: const Icon(Icons.edit_outlined),
                                color: BrandTokens.acqua,
                                onPressed: () => _editListItem(index),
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
              style: BrandTextChild.small.copyWith(color: BrandTokens.muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListTabs() {
    final tabs = <Widget>[];
    for (final list in _lists) {
      final selected = list.id == _activeListId;
      tabs.add(
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: InkWell(
            onTap: () => _switchList(list.id),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: BrandTokens.tap),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    list.title,
                    style: BrandTextChild.body.copyWith(
                      color: BrandTokens.onColor,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 2,
                    width: 28,
                    color: selected ? BrandTokens.onColor : Colors.transparent,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    tabs.add(
      InkWell(
        onTap: _showNewListDialog,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: BrandTokens.tap),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('+ Nowa'),
                style: BrandTextChild.body.copyWith(
                  color: BrandTokens.onColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              const SizedBox(height: 2, width: 28),
            ],
          ),
        ),
      ),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: tabs),
    );
  }

  Future<void> _showNewListDialog() async {
    final titleController = TextEditingController();
    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('Nowa lista')),
        content: TextField(
          controller: titleController,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: context.tr('Tytuł listy'),
            hintText: context.tr('np. Szkoła, Zakupy, Na wakacje'),
          ),
          onSubmitted: (_) => Navigator.pop(dialogContext, true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('Anuluj')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: BrandTokens.acqua,
              foregroundColor: BrandTokens.onColor,
            ),
            child: Text(context.tr('Utwórz')),
          ),
        ],
      ),
    );

    final title = titleController.text.trim();
    titleController.dispose();

    if (created != true || !mounted) {
      return;
    }

    _createNewList(title.isEmpty ? 'Lista ${_lists.length + 1}' : title);
  }

  void _createNewList(String title) {
    final list = ChildTodoList(
      id: 'list_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
    );

    setState(() {
      _lists.add(list);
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
    final controller = TextEditingController(text: item.text);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('Edytuj element')),
        content: TextField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            hintText: context.tr('Treść elementu'),
          ),
          onSubmitted: (_) => Navigator.pop(dialogContext, true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('Anuluj')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: BrandTokens.acqua,
            ),
            child: Text(context.tr('Zapisz')),
          ),
        ],
      ),
    );

    final text = controller.text.trim();
    controller.dispose();
    if (saved != true || !mounted) {
      return;
    }
    if (text.isEmpty || text == item.text) {
      return;
    }
    if (index >= _listItems.length || _listItems[index].id != item.id) {
      return;
    }

    setState(() => _listItems[index].text = text);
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
