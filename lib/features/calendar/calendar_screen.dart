import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/models.dart';
import '../../../providers/app_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../utils/calendar_date_utils.dart';
import '../../../utils/demo_time.dart';
import '../../../utils/layout_utils.dart';
import '../../../widgets/brand_expand_add_button.dart';
import '../../../widgets/brand_page_header.dart';
import '../../../widgets/brand_segmented_control.dart';
import '../../../widgets/parent_tab_scaffold.dart';
import '../../../widgets/google_style_month_calendar.dart';
import '../../../widgets/custody_schedule_wizard.dart';
import 'calendar_helpers.dart';
import 'widgets/legend_item.dart';
import 'widgets/selected_day_card.dart';
import 'widgets/add_event_sheet.dart';
import 'widgets/swap_request_sheet.dart';
import 'widgets/schedule_setup_banner.dart';
import 'widgets/day_action_buttons.dart';
import 'widgets/month_week_toggle.dart';
import 'widgets/pending_schedule_banner.dart';
import 'widgets/week_view.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';

/// Optional embedded header for the child panel (Stage 7b).
/// When null, parent calendar chrome is unchanged.
typedef ChildCalendarHeaderBuilder = Widget Function(
  BuildContext context,
  CalendarViewMode viewMode,
  ValueChanged<CalendarViewMode> onViewModeChanged,
);

class CalendarScreen extends StatefulWidget {
  /// Gdy false (IndexedStack), ukryj FAB — inaczej dubluje się z innymi zakładkami.
  final bool isTabActive;
  final DateTime? focusDay;
  final int focusRequestId;
  final VoidCallback? onScheduleRejected;

  /// Parent dashboard: leave calendar tab (tab history / Start).
  final VoidCallback? onBack;

  /// Child panel only: replaces [ParentTabScaffold] header. Default null =
  /// today's parent widget tree.
  final ChildCalendarHeaderBuilder? childHeaderBuilder;

  const CalendarScreen({
    super.key,
    this.isTabActive = true,
    this.focusDay,
    this.focusRequestId = 0,
    this.onScheduleRejected,
    this.onBack,
    this.childHeaderBuilder,
  });

  @override
  State<CalendarScreen> createState() => CalendarScreenState();
}

class CalendarScreenState extends State<CalendarScreen> {
  /// Legenda (Mama/Tata) pod nawigacją miesiąca — tylko prezentacja.
  Widget? _legend;

  DateTime _focusedDay = DemoTime.now();
  DateTime _selectedDay = DemoTime.now();

  /// Mobile: „Wybrany dzień” only after the user taps a day (mockup).
  bool _showSelectedDayCard = false;
  CalendarViewMode _viewMode = CalendarViewMode.month;
  Timer? _liveRefreshTimer;
  final ScrollController _mobileScrollController = ScrollController();
  final GlobalKey _selectedDaySectionKey = GlobalKey();

  static const _liveRefreshInterval = Duration(seconds: 12);
  static const _pendingLiveRefreshInterval = Duration(seconds: 4);

  @override
  void initState() {
    super.initState();
    if (widget.focusDay != null) {
      _jumpToDay(widget.focusDay!);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _startLiveRefresh());
  }

  @override
  void didUpdateWidget(CalendarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusRequestId != oldWidget.focusRequestId &&
        widget.focusDay != null) {
      _jumpToDay(widget.focusDay!);
    }
  }

  void _jumpToDay(DateTime day, {bool showSelectedDayCard = true}) {
    final normalized = DateTime(day.year, day.month, day.day);
    setState(() {
      _focusedDay = normalized;
      _selectedDay = normalized;
      // Deep-link from Start opens the card; plain tab entry does not.
      if (showSelectedDayCard) {
        _showSelectedDayCard = true;
      }
    });
  }

  /// Mobile: card only after a tap, and only if that day is still in view.
  bool get _mobileShowsSelectedDayCard {
    if (!_showSelectedDayCard) return false;
    if (_viewMode != CalendarViewMode.week) return true;
    return weekDaysContaining(_focusedDay).any(
      (d) =>
          d.year == _selectedDay.year &&
          d.month == _selectedDay.month &&
          d.day == _selectedDay.day,
    );
  }

  void _setViewMode(CalendarViewMode mode) {
    setState(() {
      _viewMode = mode;
      _showSelectedDayCard = false;
    });
  }

  void _closeSelectedDayCard() {
    if (!_showSelectedDayCard) return;
    setState(() => _showSelectedDayCard = false);
  }

  /// Closes the day card first; otherwise leaves the calendar tab.
  bool handleBack() {
    if (_showSelectedDayCard) {
      _closeSelectedDayCard();
      return true;
    }
    if (widget.onBack != null) {
      widget.onBack!();
      return true;
    }
    return false;
  }

  Duration _currentLiveRefreshInterval() {
    final calendar = context.read<CalendarProvider>();
    if (calendar.hasPendingScheduleApproval) {
      return _pendingLiveRefreshInterval;
    }
    return _liveRefreshInterval;
  }

  void _startLiveRefresh() {
    if (!mounted) {
      return;
    }

    final isDemo = context.read<AppProvider>().isDemoMode;
    if (isDemo) {
      return;
    }

    unawaited(context.read<CalendarProvider>().load(silent: true));
    _scheduleNextLiveRefresh();
  }

  void _scheduleNextLiveRefresh() {
    _liveRefreshTimer?.cancel();
    if (!mounted || context.read<AppProvider>().isDemoMode) {
      return;
    }
    _liveRefreshTimer = Timer(_currentLiveRefreshInterval(), () async {
      if (!mounted || context.read<AppProvider>().isDemoMode) {
        return;
      }
      await context.read<CalendarProvider>().load(silent: true);
      if (!mounted) {
        return;
      }
      _scheduleNextLiveRefresh();
    });
  }

  @override
  void dispose() {
    _liveRefreshTimer?.cancel();
    _mobileScrollController.dispose();
    super.dispose();
  }

  void _scrollSelectedDayIntoView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _selectedDaySectionKey.currentContext;
      if (ctx == null || !mounted) {
        return;
      }
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
        alignment: 0.05,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final calendar = context.watch<CalendarProvider>();
    final user = context.watch<AppProvider>().currentUser;
    final isChild = user?.role == UserRole.child;
    final isReadOnly =
        user?.role == UserRole.observer || user?.role == UserRole.child;
    final roleColor = switch (user?.role) {
      UserRole.parentA => BrandTokens.parentA,
      UserRole.parentB => BrandTokens.parentB,
      UserRole.child => BrandTokens.solace,
      _ => BrandTokens.acqua,
    };

    final dayCounts = countCustodyDaysInMonth(
      focusedMonth: _focusedDay,
      getSlotsForDay: calendar.getSlotsForDay,
    );

    final isChildChrome = widget.childHeaderBuilder != null;
    final legend = isChildChrome
        ? null
        : Wrap(
            spacing: BrandTokens.space16,
            runSpacing: BrandTokens.space4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LegendItem(
                color: BrandTokens.calendarFillA,
                markerBorder: BrandTokens.brand,
                label:
                    '${context.tr('Mama')}: ${dayCounts.parentA} ${context.tr('dni')}',
                labelColor: BrandTokens.ink,
                fontSize: 13,
                markerSize: 14,
              ),
              LegendItem(
                color: BrandTokens.calendarFillB,
                markerBorder: BrandTokens.brand,
                label:
                    '${context.tr('Tata')}: ${dayCounts.parentB} ${context.tr('dni')}',
                labelColor: BrandTokens.ink,
                fontSize: 13,
                markerSize: 14,
              ),
            ],
          );
    final calendarBody = ColoredBox(
      color: BrandTokens.bg,
      child: _buildCalendarTab(
        context,
        calendar,
        roleColor,
        isReadOnly,
        user?.id,
        legend: legend,
      ),
    );

    final childHeaderBuilder = widget.childHeaderBuilder;
    if (childHeaderBuilder != null) {
      return Scaffold(
        backgroundColor: BrandTokens.bg,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            childHeaderBuilder(
              context,
              _viewMode,
              _setViewMode,
            ),
            Expanded(child: calendarBody),
          ],
        ),
      );
    }

    final canEdit = !(isChild || isReadOnly);
    final workspaceName =
        context.watch<AppProvider>().currentWorkspace?.name.trim() ?? '';
    final eyebrow = workspaceName.isEmpty ? '' : workspaceName.toUpperCase();
    final onBack = widget.onBack == null ? null : () => handleBack();
    // Switcher + „Zmiana grafiku”. Na wąskim ekranie jeden wiersz się nie mieści.
    final calendarActionsStacked = canEdit &&
        MediaQuery.sizeOf(context).width < LayoutTokens.sideBySideCalendarMin;
    final scheduleButton = canEdit
        ? BrandPillButton(
            label: context.tr('Zmiana grafiku'),
            onPressed: () => _openScheduleWizard(context),
            badge: calendar.hasPendingScheduleApproval
                ? ExcludeSemantics(
                    child: SizedBox(
                      width: 10,
                      height: 10,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: BrandTokens.accent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  )
                : null,
          )
        : null;
    final actionBar = calendarActionsStacked
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MonthWeekToggle(
                mode: _viewMode,
                onChanged: _setViewMode,
                onLightGround: true,
                width: null,
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: scheduleButton,
              ),
            ],
          )
        : SizedBox(
            height: brandSegmentHeightFor(context),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                MonthWeekToggle(
                  mode: _viewMode,
                  onChanged: _setViewMode,
                  onLightGround: true,
                ),
                const Spacer(),
                if (scheduleButton != null) scheduleButton,
              ],
            ),
          );

    return ParentTabScaffold(
      headerColor: BrandTokens.bg,
      extraTopGap: 0,
      headerBodyGap: BrandTokens.space4,
      headerHeight: brandPageHeaderHeight(
            context,
            hasBack: onBack != null,
            hasEyebrow: eyebrow.isNotEmpty,
            hasMeta: false,
            hasActionBelowRule: true,
          ) +
          (calendarActionsStacked ? brandSegmentHeightFor(context) + 8 : 0),
      header: BrandPageHeader(
        title: context.tr('Kalendarz'),
        eyebrow: eyebrow,
        onBack: onBack,
        actionBelowRule: actionBar,
      ),
      floatingActionButton: canEdit && widget.isTabActive
          ? BrandExpandAddButton.asFab(
              label: context.tr('Dodaj'),
              onPressed: () => _addEvent(context),
            )
          : null,
      body: ColoredBox(
        color: BrandTokens.bg,
        child: calendarBody,
      ),
    );
  }

  Widget _buildCalendarTab(
    BuildContext context,
    CalendarProvider calendar,
    Color roleColor,
    bool isReadOnly,
    String? userId, {
    Widget? legend,
  }) {
    _legend = legend;
    final twoPane = useTwoPaneLayout(context);

    return Column(
      children: [
        if (calendar.isLoading && calendar.isEmpty)
          const LinearProgressIndicator(minHeight: 2),
        if (calendar.error != null &&
            calendar.isEmpty &&
            !calendar.loadedFromApi)
          MaterialBanner(
            content: Text(
              context.tr(
                  'Nie udało się załadować kalendarza. Sprawdź połączenie i spróbuj ponownie.'),
            ),
            actions: [
              TextButton(
                onPressed: () => context.read<CalendarProvider>().load(),
                style: TextButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BrandTokens.buttonBorderRadius,
                  ),
                ),
                child: Text(context.tr('Odśwież')),
              ),
            ],
          ),
        if (!isReadOnly && calendar.shouldPromptScheduleSetup)
          ScheduleSetupBanner(onPressed: () => _openScheduleWizard(context)),
        // v7: baner ukryty wizualnie (logika Accept/Reject zachowana).
        if (!isReadOnly && calendar.hasPendingScheduleApproval)
          Visibility(
            visible: false,
            maintainState: true,
            child: PendingScheduleBanner(
              schedule: calendar.custodySchedule!,
              canRespond: calendar.canRespondToPendingSchedule(userId),
              keyboardAcceptAutofocus: false,
              onAccept: () => _respondToSchedule(context, approve: true),
              onReject: () => _respondToSchedule(context, approve: false),
            ),
          ),
        Expanded(
          child: twoPane
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _buildCalendarBody(
                        context,
                        calendar,
                        isReadOnly,
                        openDaySheet: false,
                      ),
                    ),
                    const VerticalDivider(width: 1, color: BrandTokens.hair),
                    SizedBox(
                      width: 340,
                      child: _buildDaySidePanel(
                        context,
                        calendar,
                        isReadOnly,
                      ),
                    ),
                  ],
                )
              : _buildMobileCalendarStack(
                  context,
                  calendar,
                  isReadOnly,
                ),
        ),
      ],
    );
  }

  /// Phone layout: one scroll — calendar + „Wybrany dzień” move up together.
  Widget _buildMobileCalendarStack(
    BuildContext context,
    CalendarProvider calendar,
    bool isReadOnly,
  ) {
    final day = _selectedDay;
    final slots = calendar.getSlotsForDay(day);
    final events = calendar.getEventsForDay(day);
    final slot = slots.isNotEmpty ? slots.first : null;
    final isPending = calendar.hasPendingExceptionForDay(day);
    final isException = calendar.isExceptionDay(day);
    final media = MediaQuery.of(context);
    final showDayCard = _mobileShowsSelectedDayCard;
    final textScale = media.textScaler.scale(1);
    final bottomPad = media.padding.bottom + BrandTokens.space24;

    // Size the grid from the Expanded viewport (LayoutBuilder), not raw
    // screen height — otherwise the last month rows sit under the floating nav
    // on first paint and only clear after a useless bounce-scroll.
    return LayoutBuilder(
      builder: (context, constraints) {
        final avail = constraints.maxHeight;
        final bodyH = (avail - bottomPad).clamp(280.0, 560.0);
        final calendarHeight = (!showDayCard || textScale >= 1.5)
            ? bodyH
            : (_viewMode == CalendarViewMode.week
                ? (bodyH * 0.62).clamp(280.0, 400.0)
                : (bodyH * 0.58).clamp(280.0, 420.0));

        return ListView(
          controller: _mobileScrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: EdgeInsets.only(bottom: bottomPad),
          children: [
            SizedBox(
              height: calendarHeight,
              child: _buildCalendarBody(
                context,
                calendar,
                isReadOnly,
                openDaySheet: false,
                highlightSelection: showDayCard,
                onDayPicked: () {
                  setState(() => _showSelectedDayCard = true);
                  _scrollSelectedDayIntoView();
                },
              ),
            ),
            if (showDayCard)
              Padding(
                key: _selectedDaySectionKey,
                padding: const EdgeInsets.fromLTRB(
                  BrandTokens.gutter,
                  BrandTokens.space12,
                  BrandTokens.gutter,
                  BrandTokens.space16,
                ),
                child: _buildDayDetailBody(
                  context: context,
                  calendar: calendar,
                  day: day,
                  slot: slot,
                  events: events,
                  isException: isException,
                  isPending: isPending,
                  isReadOnly: isReadOnly,
                  onBeforeAction: null,
                  onClose: _closeSelectedDayCard,
                  onAddEvent: isReadOnly ? null : () => _addEvent(context),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCalendarBody(
    BuildContext context,
    CalendarProvider calendar,
    bool isReadOnly, {
    required bool openDaySheet,
    bool highlightSelection = true,
    VoidCallback? onDayPicked,
  }) {
    final selectedForUi =
        highlightSelection ? _selectedDay : DateTime(1900, 1, 1);
    if (_viewMode == CalendarViewMode.week) {
      return CalendarWeekView(
        legend: _legend,
        focusedDay: _focusedDay,
        selectedDay: selectedForUi,
        getSlotsForDay: calendar.getSlotsForDay,
        getEventsForDay: calendar.getEventsForDay,
        onDaySelected: (day) {
          setState(() {
            _selectedDay = day;
            _focusedDay = day;
          });
          onDayPicked?.call();
          if (openDaySheet) {
            _showDayDetailSheet(context, calendar, day, isReadOnly);
          }
        },
        onPreviousWeek: () {
          setState(() {
            _focusedDay = _focusedDay.subtract(const Duration(days: 7));
            _showSelectedDayCard = false;
          });
        },
        onNextWeek: () {
          setState(() {
            _focusedDay = _focusedDay.add(const Duration(days: 7));
            _showSelectedDayCard = false;
          });
        },
        // v7: przycisk „Dziś” ukryty — dzień wybiera się w siatce/liście.
        onTodayPressed: null,
      );
    }
    return _buildMonthCalendar(
      context,
      calendar,
      isReadOnly,
      openDaySheet: openDaySheet,
      selectedForUi: selectedForUi,
      onDayPicked: onDayPicked,
    );
  }

  Widget _buildMonthCalendar(
    BuildContext context,
    CalendarProvider calendar,
    bool isReadOnly, {
    required bool openDaySheet,
    required DateTime selectedForUi,
    VoidCallback? onDayPicked,
  }) {
    return GoogleStyleMonthCalendar(
      legend: _legend,
      key: ValueKey(
        'cal-${calendar.slotsRevision}-'
        '${calendar.displaySlotCount}-'
        '${calendar.custodySchedule?.id}-'
        '${calendar.custodySchedule?.status.name}-'
        '${calendar.custodySchedule?.patternType.name}-'
        '${calendar.loadedFromApi}',
      ),
      focusedDay: _focusedDay,
      selectedDay: selectedForUi,
      accentColor: AppTheme.accentColor,
      getSlotsForDay: calendar.getSlotsForDay,
      getEventsForDay: calendar.getEventsForDay,
      isExceptionDay: calendar.isExceptionDay,
      hasPendingException: calendar.hasPendingExceptionForDay,
      onDaySelected: (day) {
        setState(() {
          _selectedDay = day;
          _focusedDay = day;
        });
      },
      onDayTap: (day) {
        setState(() {
          _selectedDay = day;
          _focusedDay = day;
        });
        onDayPicked?.call();
        if (openDaySheet) {
          _showDayDetailSheet(context, calendar, day, isReadOnly);
        }
      },
      onEventDoubleTap:
          isReadOnly ? null : (event) => _showEditEventSheet(context, event),
      onMonthChanged: (month) {
        setState(() => _focusedDay = month);
      },
      // v7: „Dziś” ukryty; skrót zostaje w kodzie jako no-op path via null.
      onTodayPressed: null,
    );
  }

  Widget _buildDaySidePanel(
    BuildContext context,
    CalendarProvider calendar,
    bool isReadOnly,
  ) {
    final day = _selectedDay;
    final slots = calendar.getSlotsForDay(day);
    final events = calendar.getEventsForDay(day);
    final slot = slots.isNotEmpty ? slots.first : null;
    final isPending = calendar.hasPendingExceptionForDay(day);
    final isException = calendar.isExceptionDay(day);

    return ColoredBox(
      color: BrandTokens.bg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: _buildDayDetailBody(
          context: context,
          calendar: calendar,
          day: day,
          slot: slot,
          events: events,
          isException: isException,
          isPending: isPending,
          isReadOnly: isReadOnly,
          onBeforeAction: null,
          onAddEvent: isReadOnly ? null : () => _addEvent(context),
        ),
      ),
    );
  }

  Widget _buildDayDetailBody({
    required BuildContext context,
    required CalendarProvider calendar,
    required DateTime day,
    required CustodySlot? slot,
    required List<CalendarEvent> events,
    required bool isException,
    required bool isPending,
    required bool isReadOnly,
    required VoidCallback? onBeforeAction,
    VoidCallback? onClose,
    VoidCallback? onAddEvent,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SelectedDayCard(
          day: day,
          slot: slot,
          events: events,
          isException: isException,
          isPending: isPending,
          isReadOnly: isReadOnly,
          onClose: onClose,
          onAddEvent: onAddEvent == null
              ? null
              : () {
                  onBeforeAction?.call();
                  onAddEvent();
                },
          onEventDoubleTap: isReadOnly
              ? null
              : (event) {
                  onBeforeAction?.call();
                  _showEditEventSheet(context, event);
                },
        ),
        if (!isReadOnly) ...[
          const SizedBox(height: BrandTokens.space12),
          if (calendar.canRequestDayCustodyChange && !isPending)
            DayActionButtons(
              onRequestSwap: () {
                onBeforeAction?.call();
                _requestSwapForDay(context, day);
              },
            )
          else if (calendar.hasPendingScheduleApproval &&
              !calendar.canRequestDayCustodyChange)
            Text(
              context.tr(
                'Grafik oczekuje na akceptację. Po zatwierdzeniu zmiany dni będą możliwe tylko przez prośby.',
              ),
              style: BrandText.small.copyWith(color: BrandTokens.muted),
            )
          else if (isPending)
            Text(
              context.tr(
                'Ten dzień ma już oczekującą prośbę o zmianę opieki.',
              ),
              style: BrandText.small.copyWith(color: BrandTokens.muted),
            ),
        ],
      ],
    );
  }

  Future<void> _openScheduleWizard(BuildContext context) async {
    final calendar = context.read<CalendarProvider>();
    if (calendar.hasLockedSchedule) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(context.tr('Zmiana grafiku wymaga akceptacji')),
          content: Text(
            calendar.hasActiveSchedule
                ? context.tr(
                    'Obecny grafik pozostaje w mocy do czasu akceptacji nowej propozycji przez drugiego rodzica.')
                : context.tr(
                    'Masz już oczekującą propozycję grafiku. Nowa propozycja zastąpi poprzednią w oczekiwaniu.'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.tr('Anuluj')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BrandTokens.buttonBorderRadius,
                ),
              ),
              child: Text(context.tr('Kontynuuj')),
            ),
          ],
        ),
      );
      if (proceed != true || !context.mounted) {
        return;
      }
    }

    final accepted = await showCustodyScheduleWizard(context);
    if (accepted == true && context.mounted) {
      await _refreshSwapMessaging(context);
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            context.tr(
                'Grafik wysłany do akceptacji. Drugi rodzic zobaczy go w banerze kalendarza i w czacie.'),
          ),
          backgroundColor: AppTheme.successColor,
        ),
      );
    }
  }

  Future<void> _respondToSchedule(
    BuildContext context, {
    required bool approve,
  }) async {
    final schedule = context.read<CalendarProvider>().custodySchedule;
    if (schedule == null) {
      return;
    }

    try {
      final app = context.read<AppProvider>();
      if (app.isDemoMode) {
        await context.read<CalendarProvider>().respondToScheduleDemo(
              approve: approve,
              approvedById: app.currentUser?.id,
            );
      } else {
        await context.read<CalendarProvider>().respondToSchedule(
              scheduleId: schedule.id,
              approve: approve,
            );
      }
      if (!context.mounted) return;
      await _refreshSwapMessaging(context);
      if (!approve) {
        widget.onScheduleRejected?.call();
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            approve
                ? context.tr(
                    'Grafik zaakceptowany — kalendarz został zaktualizowany.')
                : context.tr('Propozycja grafiku została odrzucona.'),
          ),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
              context.tr(calendarActionError(error, 'odpowiedzi na grafik'))),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  void _showDayDetailSheet(
    BuildContext context,
    CalendarProvider calendar,
    DateTime day,
    bool isReadOnly,
  ) {
    setState(() {
      _selectedDay = day;
      _focusedDay = day;
    });

    final slots = calendar.getSlotsForDay(day);
    final events = calendar.getEventsForDay(day);
    final slot = slots.isNotEmpty ? slots.first : null;
    final isPending = calendar.hasPendingExceptionForDay(day);
    final isException = calendar.isExceptionDay(day);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: BrandTokens.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BrandTokens.radius),
        ),
      ),
      builder: (ctx) {
        final maxHeight = MediaQuery.of(ctx).size.height * 0.65;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  color: BrandTokens.hair,
                ),
                Flexible(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: maxHeight),
                    child: SingleChildScrollView(
                      child: _buildDayDetailBody(
                        context: context,
                        calendar: calendar,
                        day: day,
                        slot: slot,
                        events: events,
                        isException: isException,
                        isPending: isPending,
                        isReadOnly: isReadOnly,
                        onBeforeAction: () => Navigator.pop(ctx),
                        onAddEvent:
                            isReadOnly ? null : () => _addEvent(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _requestSwapForDay(BuildContext context, DateTime day) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: BrandTokens.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BrandTokens.radius),
        ),
      ),
      builder: (_) => SwapRequestSheet(
        selectedDay: day,
        onSubmitted: () => _refreshSwapMessaging(context),
      ),
    );
  }

  void _addEvent(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: BrandTokens.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BrandTokens.radius),
        ),
      ),
      builder: (_) => AddEventSheet(selectedDay: _selectedDay),
    );
  }

  void _showEditEventSheet(BuildContext context, CalendarEvent event) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: BrandTokens.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BrandTokens.radius),
        ),
      ),
      builder: (_) => AddEventSheet(
        selectedDay: calendarDayFrom(event.startDate),
        event: event,
      ),
    );
  }

  Future<void> _refreshSwapMessaging(BuildContext context) async {
    if (context.read<AppProvider>().isDemoMode) {
      return;
    }

    final appProvider = context.read<AppProvider>();
    final viewerUserId = appProvider.currentUser?.id;
    await context.read<MessagingProvider>().loadThreads(
          viewerUserId: viewerUserId,
          notifyEnabled:
              appProvider.notifyMessages && !appProvider.highConflictMode,
          silent: true,
        );
  }
}
