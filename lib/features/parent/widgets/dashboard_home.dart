import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../config/messaging_categories.dart';
import '../../../../l10n/app_strings.dart';
import '../../../../models/models.dart';
import '../../../../providers/app_provider.dart';
import '../../../../theme/app_theme.dart';
import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';
import '../../../../utils/app_browser_back.dart';
import '../../../../utils/calendar_date_utils.dart';
import '../../../../utils/demo_time.dart';
import '../../../../utils/messaging_helpers.dart';
import '../../../../widgets/app_content_shell.dart';
import '../../../../widgets/brand_widgets.dart';
import '../../../../widgets/trial_ending_banner.dart';
import '../../../screens/settings/settings_screen.dart';
import '../../settings/sections/settings_handlers.dart';

import 'dashboard_nav_row.dart';
import 'dashboard_start_labels.dart';
import 'dashboard_upcoming_section.dart';
import 'next_handover_bar.dart';
import 'onboarding_tour_card.dart';
import 'partner_pending_banner.dart';

class DashboardHome extends StatefulWidget {
  final ValueChanged<DateTime> onOpenCalendarDay;
  final ValueChanged<String> onOpenChatThread;
  final ValueChanged<String> onOpenFinanceExpense;
  final ValueChanged<String> onOpenChatCategory;
  final VoidCallback onOpenMessagingTab;
  final VoidCallback onOpenFinanceTab;

  const DashboardHome({
    super.key,
    required this.onOpenCalendarDay,
    required this.onOpenChatThread,
    required this.onOpenFinanceExpense,
    required this.onOpenChatCategory,
    required this.onOpenMessagingTab,
    required this.onOpenFinanceTab,
  });

  @override
  State<DashboardHome> createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<DashboardHome> {
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppProvider>().currentUser;
    final workspace = context.watch<AppProvider>().currentWorkspace;
    final app = context.watch<AppProvider>();
    final highConflict = app.highConflictMode && !app.isDemoMode;
    final messaging = context.watch<MessagingProvider>();
    final finance = context.watch<FinanceProvider>();
    final calendar = context.watch<CalendarProvider>();
    final languageCode = Localizations.localeOf(context).languageCode;

    final now = DemoTime.now();
    final today = calendarDayFrom(now);
    final todaySlots = calendar.getSlotsForDay(today);
    final todayCustodian =
        todaySlots.isNotEmpty ? todaySlots.first.custodian : null;
    final nextHandover = calendar.getNextHandover();

    final recentThreads = [...messaging.threads]
      ..sort((a, b) => b.lastActivity.compareTo(a.lastActivity));
    final familyThreads = recentThreads.where(isFamilyChannel).toList();
    final parentThreads =
        recentThreads.where((t) => !isFamilyChannel(t)).toList();

    final upcomingEvents = calendar.events
        .where(
          (e) => !calendarDayFrom(e.startDate).isBefore(today),
        )
        .toList()
      ..sort((a, b) => compareEventTimes(a.startDate, b.startDate));

    final viewerId = user?.id;
    final messagesCount = viewerId == null
        ? 0
        : countUnreadMessagesForViewer(parentThreads, viewerId);
    // Match Finanse header: only expenses waiting on *this* parent.
    final pendingExpenses = viewerId == null
        ? const <Expense>[]
        : (List<Expense>.from(finance.actionablePendingExpenses(viewerId))
          ..sort((a, b) => b.date.compareTo(a.date)));
    final pendingCount =
        viewerId == null ? 0 : finance.actionablePendingCount(viewerId);
    final totalPending =
        viewerId == null ? 0.0 : finance.actionablePendingTotal(viewerId);

    final children = workspace?.children ?? const <ChildProfile>[];
    final childSubject = dashboardChildSubject(
      children,
      languageCode: languageCode,
    );
    final partner = _otherParent(workspace, user?.role);
    final partnerFirst = dashboardFirstName(partner?.name);
    final chatChildLabel = children.isEmpty
        ? ''
        : (children.length > 1
            ? (languageCode == 'en' ? 'children' : 'dziećmi')
            : dashboardFirstName(children.first.name));

    // Header dark when child is with the logged-in parent (book §3.3).
    final headerDark = user?.role != null &&
        todayCustodian != null &&
        todayCustodian == user!.role;
    final headerTint = headerDark ? BrandTokens.highlight : BrandTokens.parentB;
    const heroFg = BrandTokens.ink;
    const labelFg = BrandTokens.muted;
    const logoTileColor = BrandTokens.paper;

    final heading = dashboardCustodyHeading(
      childSubject: childSubject,
      todayCustodian: todayCustodian,
      viewerRole: user?.role,
      nextHandover: nextHandover,
      languageCode: languageCode,
    );

    final nextEvent = upcomingEvents.isEmpty ? null : upcomingEvents.first;

    // Who is bringing: first name of today's custodian (outgoing holder).
    final whoBringing = _memberFirstName(workspace, todayCustodian);

    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: BrandTokens.bg,
      body: AppContentShell(
        // CustomScrollView has no padding param — reserve space under floating nav
        // so the last feed cards are not covered / scroll is not blocked.
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom,
              ),
              sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ColoredBox(
                    color: headerTint,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: topPadding + kBrandHeaderBodyHeight,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              BrandTokens.gutter,
                              topPadding + BrandTokens.space8,
                              BrandTokens.gutter,
                              0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Semantics(
                                      button: true,
                                      label: context.tr('Wróć do logowania'),
                                      child: InkWell(
                                        onTap: () =>
                                            showLogoutDialog(context),
                                        child: SizedBox(
                                          width: BrandTokens.tap,
                                          height: BrandTokens.tap,
                                          child: Center(
                                            child: Text(
                                              '←',
                                              style: TextStyle(
                                                fontSize: 22,
                                                color: heroFg,
                                                height: 1,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          top: 12,
                                        ),
                                        child: Text(
                                          dashboardEyebrowLabel(
                                            today,
                                            languageCode: languageCode,
                                          ),
                                          style: BrandText.eyebrow.copyWith(
                                            color: labelFg,
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (highConflict)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: BrandTokens.space8,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          color: AppTheme.highConflictColor,
                                          child: Text(
                                            context.tr('Tryb HC aktywny'),
                                            style: BrandText.tag.copyWith(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    InkWell(
                                      onTap: () => _openSettings(context),
                                      child: SizedBox(
                                        width: BrandTokens.tap,
                                        height: BrandTokens.tap,
                                        child: Icon(
                                          Icons.settings_outlined,
                                          color: heroFg,
                                          size: 24,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: BrandTokens.space4),
                                Text(
                                  heading,
                                  style: BrandText.hero.copyWith(
                                    color: heroFg,
                                    fontSize: 36,
                                    fontWeight: FontWeight.w400,
                                    fontVariations: const [
                                      FontVariation('opsz', 36),
                                      FontVariation('wght', 400),
                                    ],
                                    height: 1.05,
                                    letterSpacing: -0.54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 11,
                            child: Stack(
                              children: [
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  top: 4,
                                  child: SizedBox(
                                    height: 3,
                                    child: ColoredBox(
                                      color: headerDark
                                          ? BrandTokens.parentB
                                          : BrandTokens.brand,
                                    ),
                                  ),
                                ),
                                const Positioned(
                                  left: 0,
                                  top: 0,
                                  child: SizedBox(
                                    width: 22,
                                    height: 11,
                                    child:
                                        ColoredBox(color: BrandTokens.accent),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              BrandTokens.gutter,
                              8,
                              BrandTokens.gutter,
                              8,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: NextHandoverBar(
                                    handover: nextHandover,
                                    whoFirstName: whoBringing,
                                    foreground: heroFg,
                                    labelColor: labelFg,
                                    onTap: () => widget.onOpenCalendarDay(
                                      nextHandover?.date ?? today,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: BrandTokens.space12),
                                const BrandLogoTile(
                                  tileColor: logoTileColor,
                                  size: 60,
                                  padding: 7,
                                  radius: 0,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const TrialEndingBanner(),
                  const OnboardingTourCard(),
                  const PartnerPendingBanner(),
                  const SizedBox(height: BrandTokens.space8),
                  DashboardNavRow(
                    title: partnerFirst.isEmpty
                        ? context.tr('Czat')
                        : '${context.tr('Czat z')} $partnerFirst',
                    meta: dashboardUnreadMeta(
                      messagesCount,
                      languageCode: languageCode,
                    ),
                    metaEmphasized: messagesCount > 0,
                    onTap: () => _openParentChat(parentThreads),
                  ),
                  DashboardNavRow(
                    title: context.tr('Kalendarz'),
                    meta: dashboardCalendarMeta(
                      nextEvent,
                      languageCode: languageCode,
                    ),
                    onTap: () => widget.onOpenCalendarDay(
                      nextEvent == null
                          ? today
                          : calendarDayFrom(nextEvent.startDate),
                    ),
                  ),
                  DashboardNavRow(
                    title: context.tr('Finanse'),
                    meta: dashboardFinanceMeta(
                      pendingCount: pendingCount,
                      totalPending: totalPending,
                      languageCode: languageCode,
                    ),
                    metaEmphasized: pendingCount > 0,
                    onTap: () => _openFinance(pendingExpenses),
                  ),
                  DashboardNavRow(
                    title: chatChildLabel.isEmpty
                        ? context.tr('Czat')
                        : '${context.tr('Czat z')} $chatChildLabel',
                    meta: _familyMeta(context, familyThreads),
                    onTap: () => _openFamilyChat(familyThreads),
                  ),
                  DashboardUpcomingSection(
                    events: upcomingEvents,
                    viewerRole: user?.role,
                    custodianForDay: (day) {
                      final slots = calendar.getSlotsForDay(day);
                      return slots.isEmpty ? null : slots.first.custodian;
                    },
                    onOpenDay: widget.onOpenCalendarDay,
                    onOpenAll: () => widget.onOpenCalendarDay(today),
                  ),
                  const SizedBox(height: BrandTokens.space32),
                ],
              ),
            ),
            ),
          ],
        ),
      ),
    );
  }

  void _openParentChat(List<MessageThread> parentThreads) {
    if (parentThreads.isNotEmpty) {
      widget.onOpenChatThread(parentThreads.first.id);
      return;
    }
    widget.onOpenMessagingTab();
  }

  void _openFamilyChat(List<MessageThread> familyThreads) {
    if (familyThreads.isNotEmpty) {
      widget.onOpenChatThread(familyThreads.first.id);
      return;
    }
    widget.onOpenChatCategory(familyCategoryChannel);
  }

  void _openFinance(List<Expense> pendingExpenses) {
    if (pendingExpenses.isNotEmpty) {
      widget.onOpenFinanceExpense(pendingExpenses.first.id);
      return;
    }
    widget.onOpenFinanceTab();
  }

  String _familyMeta(
    BuildContext context,
    List<MessageThread> familyThreads,
  ) {
    if (familyThreads.isEmpty) {
      return context.tr('Otwórz czat');
    }
    final thread = familyThreads.first;
    if (thread.messages.isEmpty) {
      return context.tr('Otwórz czat');
    }
    final last = thread.messages.last;
    final preview = last.content.trim();
    if (preview.isEmpty) {
      return context.tr('Otwórz czat');
    }
    return preview;
  }

  AppUser? _otherParent(Workspace? workspace, UserRole? role) {
    if (workspace == null || role == null) return null;
    final target =
        role == UserRole.parentA ? UserRole.parentB : UserRole.parentA;
    for (final member in workspace.members) {
      if (member.role == target) return member;
    }
    return null;
  }

  String? _memberFirstName(Workspace? workspace, UserRole? role) {
    if (workspace == null || role == null) return null;
    for (final member in workspace.members) {
      if (member.role == role) {
        return dashboardFirstName(member.name);
      }
    }
    return null;
  }

  void _openSettings(BuildContext context) {
    markBrowserHistoryForward();
    // Root navigator so dashboard PopScope / tab history cannot trap ←.
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => const SettingsScreen(),
      ),
    );
  }
}
