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
import '../../../../widgets/trial_ending_banner.dart';
import '../../../screens/settings/settings_screen.dart';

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

    final pendingExpenses = finance.expenses
        .where((e) => e.status == ExpenseStatus.pending)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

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
    final pendingCount = finance.pendingCount;
    final totalPending = finance.totalPending;

    final children = workspace?.children ?? const <ChildProfile>[];
    final childSubject = dashboardChildSubject(
      children,
      languageCode: languageCode,
    );
    final firstName = dashboardFirstName(user?.name);
    final partner = _otherParent(workspace, user?.role);
    final partnerFirst = dashboardFirstName(partner?.name);
    final chatChildLabel = children.isEmpty
        ? ''
        : (children.length > 1
            ? (languageCode == 'en' ? 'children' : 'dziećmi')
            : dashboardFirstName(children.first.name));

    final headerTint = dashboardHeaderIsParentA(todayCustodian)
        ? BrandTokens.headerParentA
        : (todayCustodian == UserRole.parentB
            ? BrandTokens.headerParentB
            : BrandTokens.headerParentA);

    final heading = dashboardCustodyHeading(
      childSubject: childSubject,
      todayCustodian: todayCustodian,
      viewerRole: user?.role,
      nextHandover: nextHandover,
      languageCode: languageCode,
    );

    final nextEvent = upcomingEvents.isEmpty ? null : upcomingEvents.first;
    final accentA = BrandTokens.parentA;
    final accentB = BrandTokens.solace;
    final accentFinance = BrandTokens.action;
    final accentChild = BrandTokens.acqua;

    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: BrandTokens.bg,
      body: AppContentShell(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ColoredBox(
                    color: headerTint,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        BrandTokens.gutter,
                        topPadding + BrandTokens.space16,
                        BrandTokens.gutter,
                        BrandTokens.space16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      dashboardEyebrowLabel(
                                        today,
                                        languageCode: languageCode,
                                      ),
                                      style: BrandText.eyebrow.copyWith(
                                        color: BrandTokens.muted,
                                      ),
                                    ),
                                    if (firstName.isNotEmpty) ...[
                                      const SizedBox(height: BrandTokens.space4),
                                      Text(
                                        firstName,
                                        style: BrandText.small.copyWith(
                                          color: BrandTokens.olive,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (highConflict)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    right: BrandTokens.space8,
                                    top: BrandTokens.space4,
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
                                child: const SizedBox(
                                  width: BrandTokens.tap,
                                  height: BrandTokens.tap,
                                  child: Icon(
                                    Icons.settings_outlined,
                                    color: BrandTokens.olive,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: BrandTokens.space16),
                          Text(
                            heading,
                            style: BrandText.display.copyWith(
                              color: BrandTokens.ink,
                              fontSize: 34,
                            ),
                          ),
                          const SizedBox(height: BrandTokens.space8),
                          NextHandoverBar(
                            handover: nextHandover,
                            accentColor: dashboardHeaderIsParentA(todayCustodian)
                                ? BrandTokens.parentA
                                : BrandTokens.parentB,
                            onTap: () => widget.onOpenCalendarDay(
                              nextHandover?.date ?? today,
                            ),
                          ),
                          const SizedBox(height: BrandTokens.space16),
                          _LogoHorizon(),
                        ],
                      ),
                    ),
                  ),
                  const TrialEndingBanner(),
                  const OnboardingTourCard(),
                  const PartnerPendingBanner(),
                  const SizedBox(height: BrandTokens.space8),
                  DashboardNavRow(
                    number: '01',
                    title: partnerFirst.isEmpty
                        ? context.tr('Czat')
                        : '${context.tr('Czat z')} $partnerFirst',
                    meta: dashboardUnreadMeta(
                      messagesCount,
                      languageCode: languageCode,
                    ),
                    accent: accentA,
                    metaEmphasized: messagesCount > 0,
                    onTap: () => _openParentChat(parentThreads),
                  ),
                  const _HairLine(),
                  DashboardNavRow(
                    number: '02',
                    title: context.tr('Kalendarz'),
                    meta: dashboardCalendarMeta(
                      nextEvent,
                      languageCode: languageCode,
                    ),
                    accent: accentB,
                    onTap: () => widget.onOpenCalendarDay(
                      nextEvent == null
                          ? today
                          : calendarDayFrom(nextEvent.startDate),
                    ),
                  ),
                  const _HairLine(),
                  DashboardNavRow(
                    number: '03',
                    title: context.tr('Finanse'),
                    meta: dashboardFinanceMeta(
                      pendingCount: pendingCount,
                      totalPending: totalPending,
                      languageCode: languageCode,
                    ),
                    accent: accentFinance,
                    metaEmphasized: pendingCount > 0,
                    onTap: () => _openFinance(pendingExpenses),
                  ),
                  const _HairLine(),
                  DashboardNavRow(
                    number: '04',
                    title: chatChildLabel.isEmpty
                        ? context.tr('Czat')
                        : '${context.tr('Czat z')} $chatChildLabel',
                    meta: _familyMeta(context, familyThreads),
                    accent: accentChild,
                    onTap: () => _openFamilyChat(familyThreads),
                  ),
                  DashboardUpcomingSection(
                    events: upcomingEvents,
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

  void _openSettings(BuildContext context) {
    markBrowserHistoryForward();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SettingsScreen(),
      ),
    );
  }
}

class _LogoHorizon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          const Positioned(
            left: 0,
            right: 0,
            top: 18,
            child: ColoredBox(
              color: BrandTokens.solace,
              child: SizedBox(height: BrandTokens.lineWidth),
            ),
          ),
          Image.asset(
            'assets/branding/logo_znak.png',
            width: 36,
            height: 36,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.home_outlined,
              size: 28,
              color: BrandTokens.solace,
            ),
          ),
        ],
      ),
    );
  }
}

class _HairLine extends StatelessWidget {
  const _HairLine();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: BrandTokens.gutter),
      child: ColoredBox(
        color: BrandTokens.hair,
        child: SizedBox(height: BrandTokens.hairlineWidth, width: double.infinity),
      ),
    );
  }
}
