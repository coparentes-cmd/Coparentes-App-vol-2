import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../models/models.dart';
import '../../../providers/app_provider.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../utils/calendar_date_utils.dart';
import '../../../utils/demo_time.dart';
import '../../../utils/app_browser_back.dart';
import '../../../utils/tab_history_stack.dart';
import '../../../utils/messaging_helpers.dart';
import '../../../l10n/locale_policy.dart';
import '../../screens/calendar/calendar_screen.dart';
import '../../screens/messaging/messaging_screen.dart';
import 'widgets/child_todo_models.dart';
import 'widgets/mood_button.dart';
import 'widgets/child_stone.dart';
import 'widgets/child_stone_hints.dart';
import 'widgets/child_stone_palette.dart';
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
  int _mood = 3;
  final List<ChildTodoList> _lists = [];
  String? _activeListId;
  final TextEditingController _listItemController = TextEditingController();
  final FocusNode _listItemFocus = FocusNode();
  String? _loadedListUserId;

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
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppProvider>().currentUser;
    final firstName = user?.name.split(' ').first ?? 'Zosiu';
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
            _wrapStoneDestination(
              title: context.tr('Kalendarz'),
              child: const CalendarScreen(),
            ),
            _wrapStoneDestination(
              title: context.tr('Czat'),
              child: MessagingScreen(
                key: _messagingKey,
                familyOnly: true,
                isTabActive: _selectedIndex == _chatIndex,
              ),
            ),
            _buildListTab(),
          ],
        ),
      ),
    );
  }

  Widget _wrapStoneDestination({
    required String title,
    required Widget child,
  }) {
    return Column(
      children: [
        Material(
          color: BrandTokens.olive,
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: BrandTokens.tap,
              child: Row(
                children: [
                  IconButton(
                    tooltip: context.tr('Wróć'),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: BrandTokens.creamLight,
                    ),
                    onPressed: () => _navigateToTab(_hubIndex),
                  ),
                  Expanded(
                    child: Text(
                      title,
                      style: BrandText.bodyStrong.copyWith(
                        color: BrandTokens.creamLight,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(child: child),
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
    final userId = context.watch<AppProvider>().currentUser?.id;
    final slots = calendar.getSlotsForDay(now);
    final eventsToday = calendar.getEventsForDay(now);
    final slot = slots.isNotEmpty ? slots.first : null;
    final sleepLine = ChildStoneHints.sleepAtParent(slot?.custodian);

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

    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheW =
        (MediaQuery.sizeOf(context).width * dpr).round().clamp(320, 1290);

    // Solid fill in widget tests — JPEG decode differs Mac vs Linux CI goldens.
    final useSolidGrass = WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgetsFlutterBinding');

    return Stack(
      fit: StackFit.expand,
      children: [
        if (useSolidGrass)
          const ColoredBox(color: BrandTokens.olive)
        else
          Image.asset(
            'assets/branding/grass-olive.jpg',
            fit: BoxFit.cover,
            cacheWidth: cacheW,
            filterQuality: FilterQuality.low,
            errorBuilder: (_, __, ___) =>
                const ColoredBox(color: BrandTokens.olive),
          ),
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
              final stoneW =
                  (constraints.maxWidth * 0.78).clamp(220.0, 300.0);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 4, 0),
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/branding/logo_znak.png',
                          height: 28,
                          cacheWidth: (28 * dpr).round(),
                          errorBuilder: (_, __, ___) => const SizedBox(
                            width: 28,
                            height: 28,
                          ),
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
                                shadows: const [
                                  Shadow(
                                    offset: Offset(0, 1),
                                    blurRadius: 6,
                                    color: Color(0x8014160A),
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
                            '${context.tr('Cześć')}, $firstName!',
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
                              shadows: const [
                                Shadow(
                                  offset: Offset(0, 2),
                                  blurRadius: 10,
                                  color: Color(0x8014160A),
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
                            shadows: const [
                              Shadow(
                                offset: Offset(0, 1),
                                blurRadius: 6,
                                color: Color(0x8014160A),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(top: 8, bottom: 24),
                      child: SizedBox(
                        height: stoneW * 3.15,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              top: 8,
                              right: -stoneW * 0.18,
                              child: ChildStone(
                                label: context.tr('Plan na dziś'),
                                hint: planHint,
                                fill: ChildStonePalette.planFill,
                                gradientTop: ChildStonePalette.planTop,
                                shadowTint: ChildStonePalette.planShadow,
                                textColor: ChildStonePalette.planText,
                                rotationDegrees: 6,
                                width: stoneW,
                                semanticsLabel:
                                    '${context.tr('Plan na dziś')}, $planHint, ${context.tr('przycisk')}',
                                onTap: () => _navigateToTab(_planIndex),
                              ),
                            ),
                            Positioned(
                              top: stoneW * 0.62,
                              left: -stoneW * 0.16,
                              child: ChildStone(
                                label: context.tr('Kalendarz'),
                                hint: calendarHint,
                                fill: ChildStonePalette.calendarFill,
                                gradientTop: ChildStonePalette.calendarTop,
                                shadowTint: ChildStonePalette.calendarShadow,
                                textColor: ChildStonePalette.calendarText,
                                rotationDegrees: -5,
                                width: stoneW,
                                semanticsLabel: calendarHint.isEmpty
                                    ? '${context.tr('Kalendarz')}, ${context.tr('przycisk')}'
                                    : '${context.tr('Kalendarz')}, $calendarHint, ${context.tr('przycisk')}',
                                onTap: () => _navigateToTab(_calendarIndex),
                              ),
                            ),
                            Positioned(
                              top: stoneW * 1.28,
                              right: -stoneW * 0.14,
                              child: ChildStone(
                                label: context.tr('Czat'),
                                hint: chatHint,
                                fill: ChildStonePalette.chatFill,
                                gradientTop: ChildStonePalette.chatTop,
                                shadowTint: ChildStonePalette.chatShadow,
                                textColor: ChildStonePalette.chatText,
                                rotationDegrees: 4,
                                width: stoneW,
                                semanticsLabel: chatHint.isEmpty
                                    ? '${context.tr('Czat')}, ${context.tr('przycisk')}'
                                    : '${context.tr('Czat')}, $chatHint, ${context.tr('przycisk')}',
                                onTap: () => _navigateToTab(_chatIndex),
                              ),
                            ),
                            Positioned(
                              top: stoneW * 1.95,
                              left: -stoneW * 0.12,
                              child: ChildStone(
                                label: context.tr('Lista'),
                                hint: listHint,
                                fill: ChildStonePalette.listFill,
                                gradientTop: ChildStonePalette.listTop,
                                shadowTint: ChildStonePalette.listShadow,
                                textColor: ChildStonePalette.listText,
                                rotationDegrees: -4,
                                width: stoneW,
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
    final calendar = context.watch<CalendarProvider>();
    final workspace = context.watch<AppProvider>().currentWorkspace;
    final slots = calendar.getSlotsForDay(now);
    final events = calendar.getEventsForDay(now);
    final slot = slots.isNotEmpty ? slots.first : null;
    final custodianLabel = _custodianLabel(slot?.custodian);
    final handoverHint = _handoverHint(slots, now, workspace);

    return Scaffold(
      backgroundColor: BrandTokens.bg,
      appBar: AppBar(
        backgroundColor: BrandTokens.olive,
        foregroundColor: BrandTokens.creamLight,
        elevation: 0,
        leading: IconButton(
          tooltip: context.tr('Wróć'),
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _navigateToTab(_hubIndex),
        ),
        title: Text(context.tr('Plan na dziś')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTodayPlanSection(
                slot: slot,
                events: events,
                custodianLabel: custodianLabel,
                handoverHint: handoverHint,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: BrandTokens.paper,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('Jak się dzisiaj czujesz?'),
                      style: BrandText.bodyStrong.copyWith(
                        color: BrandTokens.ink,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr(
                        'To tylko dla Ciebie – rodzice tego nie widzą',
                      ),
                      style: BrandText.small.copyWith(
                        color: BrandTokens.muted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        MoodButton(
                          emoji: '😢',
                          value: 1,
                          selected: _mood == 1,
                          onTap: () => setState(() => _mood = 1),
                        ),
                        MoodButton(
                          emoji: '😕',
                          value: 2,
                          selected: _mood == 2,
                          onTap: () => setState(() => _mood = 2),
                        ),
                        MoodButton(
                          emoji: '😊',
                          value: 3,
                          selected: _mood == 3,
                          onTap: () => setState(() => _mood = 3),
                        ),
                        MoodButton(
                          emoji: '😄',
                          value: 4,
                          selected: _mood == 4,
                          onTap: () => setState(() => _mood = 4),
                        ),
                        MoodButton(
                          emoji: '🤩',
                          value: 5,
                          selected: _mood == 5,
                          onTap: () => setState(() => _mood = 5),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTodayPlanSection({
    required CustodySlot? slot,
    required List<CalendarEvent> events,
    required String custodianLabel,
    required String? handoverHint,
  }) {
    final isParentA = slot?.custodian == UserRole.parentA;
    final baseColor = slot == null
        ? BrandTokens.muted
        : (isParentA ? BrandTokens.parentA : BrandTokens.parentB);
    final planFill = Color.lerp(baseColor, Colors.white, 0.92)!;
    final planBorder = Color.lerp(baseColor, Colors.white, 0.72)!;
    const planTextColor = BrandTokens.ink;
    final sortedEvents = List<CalendarEvent>.from(events)
      ..sort((a, b) => compareEventTimes(a.startDate, b.startDate));
    final hasPlan = slot != null || sortedEvents.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: slot != null ? planFill : BrandTokens.paper,
        border: slot != null ? Border.all(color: planBorder) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.today, color: planTextColor, size: 22),
              const SizedBox(width: 8),
              Text(
                context.tr('Plan na dziś'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: planTextColor,
                  fontFamily: BrandText.sans,
                ),
              ),
            ],
          ),
          if (!hasPlan) ...[
            const SizedBox(height: 12),
            Text(
              context.tr(
                'Brak planu na dziś — rodzice mogą dodać coś w kalendarzu.',
              ),
              style: const TextStyle(
                fontSize: 14,
                color: planTextColor,
                fontFamily: BrandText.sans,
              ),
            ),
          ] else ...[
            if (slot != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.home, color: planTextColor, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      custodianLabel,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: planTextColor,
                        fontFamily: BrandText.sans,
                      ),
                    ),
                  ),
                  if (slot.handoverTime != null)
                    Text(
                      'Przekazanie: ${slot.handoverTime}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: planTextColor,
                        fontWeight: FontWeight.w600,
                        fontFamily: BrandText.sans,
                      ),
                    ),
                ],
              ),
              if (slot.handoverLocation != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: planTextColor,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        slot.handoverLocation!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: planTextColor,
                          fontFamily: BrandText.sans,
                        ),
                      ),
                    ),
                  ],
                ),
              ] else if (handoverHint != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule,
                      size: 14,
                      color: planTextColor,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        handoverHint,
                        style: const TextStyle(
                          fontSize: 12,
                          color: planTextColor,
                          fontFamily: BrandText.sans,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
            if (sortedEvents.isNotEmpty) ...[
              if (slot != null) ...[
                const SizedBox(height: 12),
                const Divider(
                  height: 1,
                  color: BrandTokens.hair,
                ),
              ],
              const SizedBox(height: 12),
              ...sortedEvents.map(
                (event) {
                  final timeLabel = formatEventTimeLabel(event.startDate);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          color: event.typeColor.withValues(alpha: 0.12),
                          child: Icon(
                            event.typeIcon,
                            size: 16,
                            color: event.typeColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                timeLabel == null
                                    ? event.title
                                    : '$timeLabel  ${event.title}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: planTextColor,
                                  fontFamily: BrandText.sans,
                                ),
                              ),
                              if (event.location != null &&
                                  event.location!.isNotEmpty)
                                Text(
                                  event.location!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: planTextColor,
                                    fontFamily: BrandText.sans,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildListTab() {
    final activeList = _activeList;
    final checkedCount = _listItems.where((item) => item.checked).length;
    final listTitle = activeList?.title ?? 'Lista';

    return Scaffold(
      backgroundColor: BrandTokens.bg,
      appBar: AppBar(
        backgroundColor: BrandTokens.acqua,
        foregroundColor: BrandTokens.onColor,
        elevation: 0,
        leading: IconButton(
          tooltip: context.tr('Wróć'),
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _navigateToTab(_hubIndex),
        ),
        title: Text(
          listTitle,
          style: const TextStyle(
            color: BrandTokens.onColor,
            fontWeight: FontWeight.w600,
            fontSize: 22,
            fontFamily: BrandText.sans,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_lists.length > 1)
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                itemCount: _lists.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final list = _lists[index];
                  final selected = list.id == _activeListId;
                  return ChoiceChip(
                    label: Text(list.title),
                    selected: selected,
                    selectedColor: BrandTokens.acqua.withValues(alpha: 0.22),
                    labelStyle: TextStyle(
                      color:
                          selected ? BrandTokens.acqua : BrandTokens.ink,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: selected
                          ? BrandTokens.acqua
                          : BrandTokens.hair.withValues(alpha: 0.9),
                    ),
                    onSelected: (_) => _switchList(list.id),
                  );
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: OutlinedButton.icon(
              onPressed: _showNewListDialog,
              icon: const Icon(Icons.add),
              label: Text(context.tr('Nowa lista')),
              style: OutlinedButton.styleFrom(
                foregroundColor: BrandTokens.acqua,
                side: BorderSide(
                  color: BrandTokens.acqua.withValues(alpha: 0.55),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                minimumSize: const Size(BrandTokens.tap, BrandTokens.tap),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Material(
              elevation: 1,
              shadowColor: Colors.black26,
              color: BrandTokens.paper,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      Icons.add,
                      color: BrandTokens.acqua.withValues(alpha: 0.85),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _listItemController,
                        focusNode: _listItemFocus,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          hintText: context.tr('Dodaj element listy…'),
                          border: InputBorder.none,
                        ),
                        onSubmitted: _addListItem,
                      ),
                    ),
                    IconButton(
                      tooltip: context.tr('Dodaj'),
                      icon: const Icon(Icons.arrow_upward_rounded),
                      color: BrandTokens.acqua,
                      onPressed: () =>
                          _addListItem(_listItemController.text),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_listItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '$checkedCount / ${_listItems.length} gotowych',
                  style: const TextStyle(
                    fontSize: 13,
                    color: BrandTokens.muted,
                    fontFamily: BrandText.sans,
                  ),
                ),
              ),
            ),
          Expanded(
            child: _listItems.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.checklist_rtl,
                            size: 56,
                            color: BrandTokens.acqua.withValues(alpha: 0.35),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '$listTitle jest pusta',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: BrandTokens.ink,
                              fontFamily: BrandText.sans,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.tr('Wpisz coś powyżej.'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: BrandTokens.muted,
                              fontFamily: BrandText.sans,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: _listItems.length,
                    itemBuilder: (context, index) {
                      final item = _listItems[index];
                      return Dismissible(
                        key: ValueKey('${activeList?.id}_${item.id}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          margin: const EdgeInsets.only(bottom: 8),
                          color: BrandTokens.action.withValues(alpha: 0.85),
                          child: const Icon(
                            Icons.delete_outline,
                            color: Colors.white,
                          ),
                        ),
                        onDismissed: (_) => _removeListItem(index),
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          elevation: 0,
                          shape: const RoundedRectangleBorder(
                            side: BorderSide(color: BrandTokens.hair),
                          ),
                          child: CheckboxListTile(
                            value: item.checked,
                            activeColor: BrandTokens.acqua,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(
                              item.text,
                              style: TextStyle(
                                fontSize: 15,
                                color: item.checked
                                    ? BrandTokens.muted
                                    : BrandTokens.ink,
                                decoration: item.checked
                                    ? TextDecoration.lineThrough
                                    : null,
                                fontFamily: BrandText.sans,
                              ),
                            ),
                            secondary: IconButton(
                              tooltip: context.tr('Edytuj'),
                              icon: Icon(
                                Icons.edit_outlined,
                                color: BrandTokens.acqua.withValues(
                                  alpha: 0.9,
                                ),
                              ),
                              onPressed: () => _editListItem(index),
                            ),
                            onChanged: (value) =>
                                _toggleListItem(index, value ?? false),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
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

  /// Same wording as calendar [SelectedDayCard]: Mama = parentA, Tata = parentB.
  String _custodianLabel(UserRole? role) {
    if (role == null) {
      return context.tr('Brak informacji');
    }
    if (role == UserRole.parentA) {
      return context.tr('U Mamy');
    }
    if (role == UserRole.parentB) {
      return context.tr('U Taty');
    }
    return context.tr('Brak informacji');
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

    final nextParent = _custodianLabel(tomorrowSlot.custodian);
    return 'Jutro: $nextParent';
  }
}
