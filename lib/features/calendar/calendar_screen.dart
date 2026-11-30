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
import '../../../widgets/parent_tab_scaffold.dart';
import '../../../widgets/google_style_month_calendar.dart';
import '../../../widgets/custody_schedule_wizard.dart';
import 'calendar_helpers.dart';
import 'widgets/legend_item.dart';
import 'widgets/selected_day_card.dart';
import 'widgets/add_event_sheet.dart';
import 'widgets/swap_request_sheet.dart';
import 'widgets/schedule_setup_banner.dart';
import 'widgets/pending_schedule_banner.dart';
import 'widgets/day_action_buttons.dart';
import 'widgets/month_week_toggle.dart';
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
  final DateTime? focusDay;
  final int focusRequestId;
  final VoidCallback? onScheduleRejected;

  /// Child panel only: replaces [ParentTabScaffold] header. Default null =
  /// today's parent widget tree.
  final ChildCalendarHeaderBuilder? childHeaderBuilder;

  const CalendarScreen({
    super.key,
    this.focusDay,
    this.focusRequestId = 0,
    this.onScheduleRejected,
    this.childHeaderBuilder,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DemoTime.now();
  DateTime _selectedDay = DemoTime.now();
  CalendarViewMode _viewMode = CalendarViewMode.month;
  Timer? _liveRefreshTimer;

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

  void _jumpToDay(DateTime day) {
    final normalized = DateTime(day.year, day.month, day.day);
    setState(() {
      _focusedDay = normalized;
      _selectedDay = normalized;
    });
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
    super.dispose();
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

    // Match Finanse navy height: title row + second row (tabs there / legend here).
    final titleRowHeight = parentTabResolvedHeaderHeight(
      context,
      ParentTabScaffold.toolbarHeight,
    );
    final legendRowHeight = parentTabResolvedTabBarHeight(context);
    final calendarBody = ColoredBox(
      color: BrandTokens.bg,
      child: _buildCalendarTab(
        context,
        calendar,
        roleColor,
        isReadOnly,
        user?.id,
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
              (mode) => setState(() => _viewMode = mode),
            ),
            Expanded(child: calendarBody),
          ],
        ),
      );
    }

    final actions = isChild || isReadOnly
        ? null
        : <Widget>[
            _CalendarHeaderIconButton(
              tooltip: context.tr('Grafik opieki'),
              icon: Icons.volunteer_activism,
              backgroundColor: BrandTokens.parentA,
              onPressed: () => _openScheduleWizard(context),
            ),
            _CalendarHeaderIconButton(
              tooltip: context.tr('Nowe zdarzenie'),
              icon: Icons.add,
              backgroundColor: BrandTokens.action,
              onPressed: () => _addEvent(context),
            ),
          ];

    return ParentTabScaffold(
      headerColor: BrandTokens.olive,
      headerHeight: titleRowHeight + legendRowHeight,
      header: Column(
        children: [
          SizedBox(
            height: titleRowHeight,
            child: AppBar(
              primary: false,
              automaticallyImplyLeading: false,
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: Colors.transparent,
              foregroundColor: BrandTokens.creamLight,
              toolbarHeight: titleRowHeight,
              title: Text(
                context.tr('Kalendarz opieki'),
                style: BrandText.h2.copyWith(
                  color: BrandTokens.creamLight,
                  fontSize: 22,
                ),
              ),
              actions: actions,
            ),
          ),
          SizedBox(
            height: legendRowHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: BrandTokens.space8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LegendItem(
                      color: BrandTokens.parentA,
                      label:
                          '${context.tr('Mama')}: ${dayCounts.parentA} ${context.tr('dni')}',
                      labelColor: BrandTokens.creamLight,
                      fontSize: 13,
                      markerSize: 14,
                    ),
                    const SizedBox(width: BrandTokens.space16),
                    LegendItem(
                      color: BrandTokens.card,
                      markerBorder: BrandTokens.lineColor,
                      label:
                          '${context.tr('Tata')}: ${dayCounts.parentB} ${context.tr('dni')}',
                      labelColor: BrandTokens.creamLight,
                      fontSize: 13,
                      markerSize: 14,
                    ),
                    const SizedBox(width: BrandTokens.space16),
                    MonthWeekToggle(
                      mode: _viewMode,
                      onChanged: (mode) => setState(() => _viewMode = mode),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: calendarBody,
    );
  }

  Widget _buildCalendarTab(
    BuildContext context,
    CalendarProvider calendar,
    Color roleColor,
    bool isReadOnly,
    String? userId,
  ) {
    final twoPane = useTwoPaneLayout(context);

    return Column(
      children: [
        if (calendar.isLoading && calendar.isEmpty)
          const LinearProgressIndicator(minHeight: 2),
        if (calendar.error != null &&
            calendar.isEmpty &&
            !calendar.loadedFromApi)
          MaterialBanner(
            content: Text(context.tr('Nie udało się załadować kalendarza. Sprawdź połączenie i spróbuj ponownie.'),
            ),
            actions: [
              TextButton(
                onPressed: () =>
                    context.read<CalendarProvider>().load(),
                child: Text(context.tr('Odśwież')),
              ),
            ],
          ),
        if (!isReadOnly && calendar.shouldPromptScheduleSetup)
          ScheduleSetupBanner(onPressed: () => _openScheduleWizard(context)),
        if (!isReadOnly && calendar.hasPendingScheduleApproval)
          PendingScheduleBanner(
            schedule: calendar.custodySchedule!,
            canRespond: calendar.canRespondToPendingSchedule(userId),
            keyboardAcceptAutofocus:
                calendar.canRespondToPendingSchedule(userId),
            onAccept: () => _respondToSchedule(context, approve: true),
            onReject: () => _respondToSchedule(context, approve: false),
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
              : _buildCalendarBody(
                  context,
                  calendar,
                  isReadOnly,
                  openDaySheet: true,
                ),
        ),
      ],
    );
  }

  Widget _buildCalendarBody(
    BuildContext context,
    CalendarProvider calendar,
    bool isReadOnly, {
    required bool openDaySheet,
  }) {
    if (_viewMode == CalendarViewMode.week) {
      return CalendarWeekView(
        focusedDay: _focusedDay,
        selectedDay: _selectedDay,
        getSlotsForDay: calendar.getSlotsForDay,
        getEventsForDay: calendar.getEventsForDay,
        onDaySelected: (day) {
          setState(() {
            _selectedDay = day;
            _focusedDay = day;
          });
          if (openDaySheet) {
            _showDayDetailSheet(context, calendar, day, isReadOnly);
          }
        },
        onPreviousWeek: () {
          setState(() {
            _focusedDay = _focusedDay.subtract(const Duration(days: 7));
          });
        },
        onNextWeek: () {
          setState(() {
            _focusedDay = _focusedDay.add(const Duration(days: 7));
          });
        },
        onTodayPressed: () {
          final today = DemoTime.now();
          setState(() {
            _focusedDay = today;
            _selectedDay = today;
          });
        },
      );
    }
    return _buildMonthCalendar(
      context,
      calendar,
      isReadOnly,
      openDaySheet: openDaySheet,
    );
  }

  Widget _buildMonthCalendar(
    BuildContext context,
    CalendarProvider calendar,
    bool isReadOnly, {
    required bool openDaySheet,
  }) {
    return GoogleStyleMonthCalendar(
      key: ValueKey(
        'cal-${calendar.slotsRevision}-'
        '${calendar.displaySlotCount}-'
        '${calendar.custodySchedule?.id}-'
        '${calendar.custodySchedule?.status.name}-'
        '${calendar.custodySchedule?.patternType.name}-'
        '${calendar.loadedFromApi}',
      ),
      focusedDay: _focusedDay,
      selectedDay: _selectedDay,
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
        if (openDaySheet) {
          _showDayDetailSheet(context, calendar, day, isReadOnly);
        }
      },
      onEventDoubleTap: isReadOnly
          ? null
          : (event) => _showEditEventSheet(context, event),
      onMonthChanged: (month) {
        setState(() => _focusedDay = month);
      },
      onTodayPressed: () {
        final today = DemoTime.now();
        setState(() {
          _focusedDay = today;
          _selectedDay = today;
        });
      },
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
      color: BrandTokens.paper,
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
                ? context.tr('Obecny grafik pozostaje w mocy do czasu akceptacji nowej propozycji przez drugiego rodzica.') : context.tr('Masz już oczekującą propozycję grafiku. Nowa propozycja zastąpi poprzednią w oczekiwaniu.'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.tr('Anuluj')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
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
          content: Text(context.tr('Grafik wysłany do akceptacji. Drugi rodzic zobaczy go w banerze kalendarza i w czacie.'),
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
                ? context.tr('Grafik zaakceptowany — kalendarz został zaktualizowany.') : context.tr('Propozycja grafiku została odrzucona.'),
          ),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(context.tr(calendarActionError(error, 'odpowiedzi na grafik'))),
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
                        onAddEvent: isReadOnly
                            ? null
                            : () => _addEvent(context),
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

class _CalendarHeaderIconButton extends StatelessWidget {
  static const double _size = BrandTokens.tap;

  final String tooltip;
  final IconData icon;
  final Color backgroundColor;
  final VoidCallback onPressed;

  const _CalendarHeaderIconButton({
    required this.tooltip,
    required this.icon,
    required this.backgroundColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: BrandTokens.space8),
      child: Center(
        child: Tooltip(
          message: tooltip,
          child: Material(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(BrandTokens.radius),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: SizedBox(
                width: _size,
                height: _size,
                child: Icon(icon, color: BrandTokens.creamLight, size: 22),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
