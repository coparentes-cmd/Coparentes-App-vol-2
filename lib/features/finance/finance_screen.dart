import 'dart:async';

import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../providers/exports_provider.dart';
import '../../providers/offline_sync_provider.dart';
import '../../services/receipt_attachment_service.dart';
import '../../theme/brand_text.dart';
import '../../theme/brand_tokens.dart';
import '../../utils/app_browser_back.dart';
import '../../widgets/animated_forward_arrow.dart';
import '../../widgets/brand_button.dart';
import '../../widgets/brand_expand_add_button.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/parent_tab_scaffold.dart';
import '../../widgets/brand_page_header.dart';
import '../../widgets/google_style_month_calendar.dart'
    show CalendarPeriodNavRow;
import 'finance_view_math.dart';
import 'widgets/add_expense_sheet.dart';
import 'widgets/data_dot.dart';
import 'widgets/dispute_expense_sheet.dart';
import 'widgets/expense_detail_view.dart';
import 'widgets/finance_expense_row.dart';

enum _FinancePane { overview, list, detail, export }

class FinanceScreen extends StatefulWidget {
  final String? openExpenseId;
  final int openExpenseRequestId;

  /// Gdy false (IndexedStack), ukryj FAB — inaczej dubluje się z innymi zakładkami.
  final bool isTabActive;

  /// Powrót z zakładki (strzałka w nagłówku), gdy nie ma już panelu do cofnięcia.
  final VoidCallback? onBack;

  const FinanceScreen({
    super.key,
    this.isTabActive = true,
    this.onBack,
    this.openExpenseId,
    this.openExpenseRequestId = 0,
  });

  @override
  FinanceScreenState createState() => FinanceScreenState();
}

class FinanceScreenState extends State<FinanceScreen> {
  _FinancePane _pane = _FinancePane.overview;
  final List<_FinancePane> _paneHistory = [];
  String? _detailExpenseId;
  String? _highlightExpenseId;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  ExpenseStatus? _listStatusFilter;
  String? _listChildId;
  String? _listCategory;
  String? _listPaidBy;
  bool _settleFocus = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final app = context.read<AppProvider>();
      if (!app.isDemoMode) {
        unawaited(context.read<FinanceProvider>().load(silent: true));
        unawaited(context.read<OfflineSyncProvider>().pollFinanceNow());
        final exports = context.read<ExportsProvider>();
        if (exports.jobs.isEmpty && !exports.isLoading) {
          exports.loadExports();
        }
      }
    });

    if (widget.openExpenseId != null) {
      _scheduleOpenExpense(widget.openExpenseId!);
    }
  }

  @override
  void didUpdateWidget(FinanceScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.openExpenseRequestId != oldWidget.openExpenseRequestId &&
        widget.openExpenseId != null) {
      _scheduleOpenExpense(widget.openExpenseId!);
    }
  }

  Future<void> openExpense(String expenseId) => _openExpenseById(expenseId);

  void _scheduleOpenExpense(String expenseId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_openExpenseById(expenseId));
    });
  }

  Future<void> _openExpenseById(String expenseId) async {
    if (!mounted) return;
    final finance = context.read<FinanceProvider>();
    if (!finance.expenses.any((e) => e.id == expenseId)) {
      final app = context.read<AppProvider>();
      if (!app.isDemoMode) {
        await finance.load(silent: true);
      }
    }
    if (!mounted) return;
    _pushPane(_FinancePane.detail);
    setState(() {
      _detailExpenseId = expenseId;
      _highlightExpenseId = expenseId;
      _listStatusFilter = null;
      _settleFocus = false;
    });
  }

  void _pushPane(_FinancePane pane) {
    if (_pane == pane) return;
    _paneHistory.add(_pane);
    markBrowserHistoryForward();
    setState(() => _pane = pane);
  }

  void _goPane(_FinancePane pane) {
    setState(() {
      _pane = pane;
      if (pane == _FinancePane.overview) {
        _paneHistory.clear();
        _detailExpenseId = null;
        _settleFocus = false;
      }
    });
  }

  /// Handles in-pane back. Returns true when consumed.
  bool handleBack() {
    if (_pane == _FinancePane.detail) {
      setState(() {
        _detailExpenseId = null;
        _pane = _paneHistory.isNotEmpty
            ? _paneHistory.removeLast()
            : _FinancePane.overview;
      });
      return true;
    }
    if (_pane == _FinancePane.list) {
      if (_listStatusFilter != null ||
          _listChildId != null ||
          _listCategory != null ||
          _listPaidBy != null ||
          _settleFocus) {
        setState(() {
          _listStatusFilter = null;
          _listChildId = null;
          _listCategory = null;
          _listPaidBy = null;
          _settleFocus = false;
        });
        return true;
      }
      _goPane(_FinancePane.overview);
      return true;
    }
    if (_pane == _FinancePane.export) {
      _goPane(_FinancePane.overview);
      return true;
    }
    if (_paneHistory.isNotEmpty) {
      setState(() => _pane = _paneHistory.removeLast());
      return true;
    }
    return false;
  }

  (AppUser?, AppUser?) _resolveParents(AppProvider app) {
    AppUser? parentA;
    AppUser? parentB;
    for (final member in app.currentWorkspace?.members ?? []) {
      if (member.role == UserRole.parentA) {
        parentA = member;
      } else if (member.role == UserRole.parentB) {
        parentB = member;
      }
    }
    return (parentA, parentB);
  }

  String _firstName(AppUser? user) => user?.name.split(' ').first ?? 'Rodzic';

  String _childLabel(Expense e, List<ChildProfile> children) {
    if (e.childIds.isEmpty || e.childIds.length > 1) {
      return 'Wszystkie';
    }
    final id = e.childIds.first;
    for (final c in children) {
      if (c.id == id) return c.name.split(' ').first;
    }
    return 'Wszystkie';
  }

  String _payerLabel(Expense e, String? viewerId, List<AppUser> members) {
    final name = () {
      for (final m in members) {
        if (m.id == e.paidBy) return m.name.split(' ').first;
      }
      return 'Rodzic';
    }();
    if (viewerId != null && e.paidBy == viewerId) {
      return 'Ty';
    }
    return name;
  }

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final app = context.watch<AppProvider>();
    final user = app.currentUser;
    final isReadOnly = user?.role == UserRole.observer;
    final title = switch (_pane) {
      _FinancePane.overview => context.tr('Finanse'),
      _FinancePane.list => context.tr('Wydatki'),
      _FinancePane.detail => context.tr('Wydatek'),
      _FinancePane.export => context.tr('Eksport PDF'),
    };

    final workspaceName = app.currentWorkspace?.name.trim() ?? '';
    final eyebrow = workspaceName.isEmpty ? '' : workspaceName.toUpperCase();
    // Strzałka: najpierw cofa panel (lista / szczegół / eksport), potem zakładkę.
    final canGoBack = _pane != _FinancePane.overview || widget.onBack != null;
    final onBack = !canGoBack
        ? null
        : () {
            if (!handleBack()) widget.onBack?.call();
          };
    final showAdd =
        widget.isTabActive && _pane == _FinancePane.overview && !isReadOnly;

    final body = switch (_pane) {
      _FinancePane.overview => _buildOverview(context, finance, isReadOnly),
      _FinancePane.list => _buildList(context, finance, isReadOnly),
      _FinancePane.detail => _buildDetail(context, finance, isReadOnly),
      _FinancePane.export => _buildExport(context),
    };

    return ParentTabScaffold(
      headerColor: BrandTokens.bg,
      extraTopGap: kBrandPageHeaderTopGap,
      headerHeight: brandPageHeaderHeight(
        context,
        hasBack: onBack != null,
        hasEyebrow: eyebrow.isNotEmpty,
        hasMeta: false,
      ),
      header: BrandPageHeader(
        title: title,
        eyebrow: eyebrow,
        onBack: onBack,
      ),
      floatingActionButton: showAdd
          ? BrandExpandAddButton.asFab(
              label: context.tr('Dodaj'),
              onPressed: () => _addExpense(context, ocrMode: false),
            )
          : null,
      body: ColoredBox(
        color: BrandTokens.bg,
        child: body,
      ),
    );
  }

  Widget _buildOverview(
    BuildContext context,
    FinanceProvider finance,
    bool isReadOnly,
  ) {
    final app = context.watch<AppProvider>();
    final (parentA, parentB) = _resolveParents(app);
    final user = app.currentUser;
    final members = app.currentWorkspace?.members ?? const <AppUser>[];
    final children = app.currentWorkspace?.children ?? const <ChildProfile>[];

    final signed = (parentA != null && parentB != null && user != null)
        ? finance.signedBalanceForUser(
            userId: user.id,
            parentAId: parentA.id,
            parentBId: parentB.id,
          )
        : 0.0;
    final other = (parentA != null && parentB != null && user != null)
        ? (user.id == parentA.id ? parentB : parentA)
        : null;
    final otherName = _firstName(other);
    final String sentence;
    if (signed.abs() < 0.01) {
      sentence = context.tr('Jesteście rozliczeni');
    } else if (signed > 0) {
      sentence = '$otherName ${context.tr('ma Ci oddać')}';
    } else {
      sentence = '${context.tr('Masz oddać')} $otherName';
    }
    final since = earliestAcceptedUnsettledDate(finance.expenses);

    final monthCounting = expensesInMonth(
      finance.expenses,
      _month,
      onlyCountingStatuses: true,
    );
    final total = monthTotalAmount(monthCounting);
    final paid = (parentA != null && parentB != null)
        ? whoPaidSplit(
            monthCountingExpenses: monthCounting,
            parentAId: parentA.id,
            parentBId: parentB.id,
          )
        : (paidByA: 0.0, paidByB: 0.0);
    final childTotals = perChildTotals(monthCountingExpenses: monthCounting);
    final cats = categoryShares(monthCounting);

    final pendingToMe = user == null
        ? const <Expense>[]
        : finance.expenses
            .where((e) => finance.canRespondToExpense(e, user.id))
            .toList();
    final pendingMine = user == null
        ? const <Expense>[]
        : finance.expenses
            .where((e) => finance.isAwaitingOtherParent(e, user.id))
            .toList();

    final recent = List<Expense>.from(finance.expenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    final recentSlice = recent.take(8).toList();
    final groups = <String, List<Expense>>{};
    for (final e in recentSlice) {
      final key = '${e.date.year}-${e.date.month}-${e.date.day}';
      groups.putIfAbsent(key, () => []).add(e);
    }

    // Keep content under the translucent floating nav (glass), same as Start /
    // Czat / Kalendarz. Bottom padding only reserves scroll room past the last row.
    return ListView(
      padding: EdgeInsets.fromLTRB(
        BrandTokens.gutter,
        BrandTokens.space16,
        BrandTokens.gutter,
        MediaQuery.paddingOf(context).bottom + BrandTokens.space32,
      ),
      children: [
        Text(
          context.tr('Saldo rozliczeń').toUpperCase(),
          style: BrandText.eyebrow.copyWith(color: BrandTokens.ink),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: BrandTokens.space12),
          child: BrandTriLine(),
        ),
        Text(
          sentence,
          style: BrandText.hero.copyWith(
            color: BrandTokens.ink,
            fontSize: 20,
            fontWeight: FontWeight.w400,
            fontVariations: const [
              FontVariation('opsz', 20),
              FontVariation('wght', 400),
            ],
            height: 1.2,
          ),
        ),
        const SizedBox(height: BrandTokens.space8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: formatZloty(signed.abs(), withCurrency: false),
                  style: BrandText.hero.copyWith(
                    color: BrandTokens.ink,
                    fontSize: 34,
                    fontWeight: FontWeight.w400,
                    fontVariations: const [
                      FontVariation('opsz', 34),
                      FontVariation('wght', 400),
                    ],
                  ),
                ),
                TextSpan(
                  text: ' zł',
                  style: BrandText.hero.copyWith(
                    color: BrandTokens.ink,
                    fontSize: 34,
                    fontWeight: FontWeight.w400,
                    fontVariations: const [
                      FontVariation('opsz', 34),
                      FontVariation('wght', 400),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: BrandTokens.space8),
        Text(
          since == null
              ? context.tr('Brak wydatków do rozliczenia.')
              : '${context.tr('Z zaakceptowanych wydatków od')} ${shortDatePl(since)}, ${context.tr('jeszcze nie oddanych.')}',
          style: BrandText.small.copyWith(
            color: BrandTokens.muted,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: BrandTokens.space24),
        Builder(
          builder: (context) {
            // Missing provider (unit/golden shells) → treat as online.
            final online = _financeIsOnline(context);
            // Batch settle: disabled while offline (not queued). Legacy list OK offline.
            final settleEnabled = settleBatchActionEnabled(
              settleBatchEnabled: finance.settleBatchEnabled,
              isOnline: online,
            );
            return _QuickActions(
              showSettle: signed.abs() >= 0.01,
              settleEnabled: settleEnabled,
              isReadOnly: isReadOnly,
              onScan: () => _addExpense(
                context,
                ocrMode: true,
                autoLaunchSource: kIsWeb
                    ? ReceiptImageSource.gallery
                    : ReceiptImageSource.camera,
              ),
              onSettle: settleEnabled
                  ? () {
                      unawaited(
                        _onRozliczPressed(context, finance, user?.id),
                      );
                    }
                  : null,
              onExport: () => _pushPane(_FinancePane.export),
            );
          },
        ),
        if (pendingToMe.isNotEmpty || pendingMine.isNotEmpty) ...[
          const SizedBox(height: BrandTokens.space32),
          _SectionHeader(title: context.tr('Do decyzji')),
          ...pendingToMe.map(
            (e) => FinanceExpenseRow(
              lineOnTop: true,
              expense: e,
              viewerId: user?.id,
              childLabel: _childLabel(e, children),
              payerLabel: _payerLabel(e, user?.id, members),
              onTap: () {
                setState(() => _detailExpenseId = e.id);
                _pushPane(_FinancePane.detail);
              },
              onAccept: isReadOnly
                  ? null
                  : () => unawaited(_acceptExpense(context, e)),
              onDispute:
                  isReadOnly ? null : () => _showDisputeSheet(context, e),
            ),
          ),
          ...pendingMine.map(
            (e) => FinanceExpenseRow(
              lineOnTop: true,
              expense: e,
              viewerId: user?.id,
              childLabel: _childLabel(e, children),
              payerLabel: _payerLabel(e, user?.id, members),
              waitingLabel:
                  '${context.tr('Oczekuje na akceptację od')} $otherName',
              onTap: () {
                setState(() => _detailExpenseId = e.id);
                _pushPane(_FinancePane.detail);
              },
            ),
          ),
        ],
        const SizedBox(height: BrandTokens.space32),
        // Przełącznik miesiąca jak w Kalendarzu: ‹ tytuł ›, trójlinia nad.
        const BrandTriLine(),
        Padding(
          padding: const EdgeInsets.only(top: BrandTokens.space8),
          child: CalendarPeriodNavRow(
            label: monthTitleLocative(_month),
            fontSize: 22,
            previousTooltip: context.tr('Poprzedni miesiąc'),
            nextTooltip: context.tr('Następny miesiąc'),
            onPrevious: () => setState(() {
              _month = DateTime(_month.year, _month.month - 1);
            }),
            onNext: () => setState(() {
              _month = DateTime(_month.year, _month.month + 1);
            }),
          ),
        ),
        const SizedBox(height: BrandTokens.space8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            formatZloty(total),
            style: BrandText.amountL.copyWith(color: BrandTokens.ink),
          ),
        ),
        if (total > 0) ...[
          const SizedBox(height: BrandTokens.space16),
          Text(
            context.tr('Kto zapłacił').toUpperCase(),
            style: BrandText.eyebrow.copyWith(color: BrandTokens.ink),
          ),
          const SizedBox(height: 8),
          _WhoPaidBar(paidByA: paid.paidByA, paidByB: paid.paidByB),
          const SizedBox(height: 8),
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              _DotLegend(
                color: BrandTokens.parentA,
                label: parentA != null && user?.id == parentA.id
                    ? context.tr('Ty')
                    : _firstName(parentA),
                amount: paid.paidByA,
              ),
              _DotLegend(
                color: BrandTokens.parentB,
                label: parentB != null && user?.id == parentB.id
                    ? context.tr('Ty')
                    : _firstName(parentB),
                amount: paid.paidByB,
              ),
            ],
          ),
          const SizedBox(height: BrandTokens.space16),
          Text(
            context.tr('Na dziecko').toUpperCase(),
            style: BrandText.eyebrow.copyWith(color: BrandTokens.ink),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              for (var i = 0; i < children.length; i++)
                if ((childTotals[children[i].id] ?? 0) > 0 ||
                    childTotals.containsKey(children[i].id))
                  _DotLegend(
                    color: childDotColor(children[i].id, i),
                    label: children[i].name.split(' ').first,
                    amount: childTotals[children[i].id] ?? 0,
                  ),
              if ((childTotals[kAllChildrenBucketId] ?? 0) > 0)
                _DotLegend(
                  color: childDotColor(kAllChildrenBucketId, 0),
                  label: context.tr('Wszystkie'),
                  amount: childTotals[kAllChildrenBucketId] ?? 0,
                ),
            ],
          ),
          const SizedBox(height: BrandTokens.space16),
          Text(
            context.tr('Według kategorii').toUpperCase(),
            style: BrandText.eyebrow.copyWith(color: BrandTokens.ink),
          ),
          ...cats.map(
            (c) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  DataDot(color: categoryDotColor(c.category)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.tr(c.category),
                      style: BrandText.item.copyWith(color: BrandTokens.ink),
                    ),
                  ),
                  Text(
                    '${c.percent.round()}%',
                    style: BrandText.small.copyWith(color: BrandTokens.muted),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    formatZloty(c.amount),
                    style: BrandText.item.copyWith(color: BrandTokens.ink),
                  ),
                ],
              ),
            ),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              context.tr('Brak zaakceptowanych wydatków w tym miesiącu.'),
              style: BrandText.small.copyWith(color: BrandTokens.muted),
            ),
          ),
        const SizedBox(height: BrandTokens.space32),
        _SectionHeader(
          title: context.tr('Ostatnie operacje'),
          trailing: TextButton(
            onPressed: () {
              setState(() {
                _listStatusFilter = null;
                _settleFocus = false;
              });
              _pushPane(_FinancePane.list);
            },
            style: TextButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BrandTokens.buttonBorderRadius,
              ),
            ),
            child: Text(
              context.tr('Wszystkie'),
              style: BrandText.item.copyWith(color: BrandTokens.brand),
            ),
          ),
        ),
        if (finance.settleBatchEnabled)
          ...finance.undoableSettlements().map(
                (s) => _SettlementUndoRow(
                  settlement: s,
                  onUndo: isReadOnly
                      ? null
                      : () => unawaited(_undoSettlement(context, s)),
                ),
              ),
        for (final entry in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 4),
            child: Text(
              shortDatePl(entry.value.first.date),
              style: BrandText.dateL.copyWith(
                color: BrandTokens.ink,
                fontSize: 22,
              ),
            ),
          ),
          ...entry.value.map(
            (e) => FinanceExpenseRow(
              expense: e,
              viewerId: user?.id,
              childLabel: _childLabel(e, children),
              payerLabel: _payerLabel(e, user?.id, members),
              showBalanceEffect: true,
              onTap: () {
                setState(() => _detailExpenseId = e.id);
                _pushPane(_FinancePane.detail);
              },
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            context.tr(
              'Kwota po prawej to wpływ na Twoje saldo. Plus oznacza, że drugi rodzic ma Ci oddać, a minus, że Ty oddajesz.',
            ),
            style: BrandText.small.copyWith(color: BrandTokens.muted),
          ),
        ),
      ],
    );
  }

  Widget _buildList(
    BuildContext context,
    FinanceProvider finance,
    bool isReadOnly,
  ) {
    final app = context.watch<AppProvider>();
    final user = app.currentUser;
    final members = app.currentWorkspace?.members ?? const <AppUser>[];
    final children = app.currentWorkspace?.children ?? const <ChildProfile>[];
    final categories = finance.expenses.map((e) => e.category).toSet().toList()
      ..sort();

    var list = finance.expenses.where((e) {
      if (e.date.year != _month.year || e.date.month != _month.month) {
        return false;
      }
      if (_listStatusFilter != null && e.status != _listStatusFilter) {
        return false;
      }
      if (_listCategory != null && e.category != _listCategory) return false;
      if (_listPaidBy != null && e.paidBy != _listPaidBy) return false;
      if (_listChildId != null) {
        if (_listChildId == kAllChildrenBucketId) {
          if (e.childIds.length == 1) return false;
        } else if (!(e.childIds.isEmpty || e.childIds.contains(_listChildId))) {
          return false;
        }
      }
      if (_settleFocus &&
          user != null &&
          !(e.status == ExpenseStatus.accepted && e.paidBy == user.id)) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BrandTokens.gutter,
            BrandTokens.space8,
            BrandTokens.gutter,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: () => _goPane(_FinancePane.overview),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: Text(context.tr('Przegląd')),
                style: TextButton.styleFrom(
                  foregroundColor: BrandTokens.ink,
                  minimumSize: const Size(44, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BrandTokens.buttonBorderRadius,
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () => setState(() {
                      _month = DateTime(_month.year, _month.month - 1);
                    }),
                    icon: const Icon(Icons.chevron_left),
                    constraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  Expanded(
                    child: Text(
                      '${kMonthNamesNominative[_month.month - 1]} ${_month.year}',
                      textAlign: TextAlign.center,
                      style:
                          BrandText.bodyStrong.copyWith(color: BrandTokens.ink),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() {
                      _month = DateTime(_month.year, _month.month + 1);
                    }),
                    icon: const Icon(Icons.chevron_right),
                    constraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _FilterDropdown<String?>(
                    label: context.tr('Dziecko'),
                    value: _listChildId,
                    items: [
                      (null, context.tr('Wszystkie dzieci')),
                      ...children.map(
                        (c) => (c.id, c.name.split(' ').first),
                      ),
                      (kAllChildrenBucketId, context.tr('Wszystkie')),
                    ],
                    onChanged: (v) => setState(() => _listChildId = v),
                  ),
                  _FilterDropdown<String?>(
                    label: context.tr('Kategoria'),
                    value: _listCategory,
                    items: [
                      (null, context.tr('Wszystkie kategorie')),
                      ...categories.map((c) => (c, context.tr(c))),
                    ],
                    onChanged: (v) => setState(() => _listCategory = v),
                  ),
                  _FilterDropdown<ExpenseStatus?>(
                    label: context.tr('Status'),
                    value: _listStatusFilter,
                    items: [
                      (null, context.tr('Każdy status')),
                      ...ExpenseStatus.values.map(
                        (s) => (s, context.tr(financeStatusDisplayLabel(s))),
                      ),
                    ],
                    onChanged: (v) => setState(() {
                      _listStatusFilter = v;
                      _settleFocus = false;
                    }),
                  ),
                  _FilterDropdown<String?>(
                    label: context.tr('Kto zapłacił'),
                    value: _listPaidBy,
                    items: [
                      (null, context.tr('Oboje rodzice')),
                      if (user != null) (user.id, context.tr('Ty')),
                      for (final m in members)
                        if ((m.role == UserRole.parentA ||
                                m.role == UserRole.parentB) &&
                            m.id != user?.id)
                          (m.id, m.name.split(' ').first),
                    ],
                    onChanged: (v) => setState(() {
                      _listPaidBy = v;
                      _settleFocus = false;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '${list.length}',
                    style: BrandText.eyebrow.copyWith(color: BrandTokens.gold),
                  ),
                  const Spacer(),
                  Text(
                    formatZloty(
                      list.fold<double>(0, (s, e) => s + e.amount),
                    ),
                    style:
                        BrandText.bodyStrong.copyWith(color: BrandTokens.ink),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: BrandTokens.olive),
        Expanded(
          child: list.isEmpty
              ? Center(
                  child: Text(
                    context.tr('Brak wydatków dla tych filtrów.'),
                    style: BrandText.body.copyWith(color: BrandTokens.muted),
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                    BrandTokens.gutter,
                    BrandTokens.space8,
                    BrandTokens.gutter,
                    MediaQuery.paddingOf(context).bottom + BrandTokens.space8,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final e = list[i];
                    return FinanceExpenseRow(
                      expense: e,
                      viewerId: user?.id,
                      childLabel: _childLabel(e, children),
                      payerLabel: _payerLabel(e, user?.id, members),
                      onTap: () {
                        setState(() {
                          _detailExpenseId = e.id;
                          _highlightExpenseId = e.id;
                        });
                        _pushPane(_FinancePane.detail);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildDetail(
    BuildContext context,
    FinanceProvider finance,
    bool isReadOnly,
  ) {
    final app = context.watch<AppProvider>();
    final user = app.currentUser;
    final members = app.currentWorkspace?.members ?? const <AppUser>[];
    final children = app.currentWorkspace?.children ?? const <ChildProfile>[];
    final id = _detailExpenseId ?? _highlightExpenseId;
    Expense? expense;
    for (final e in finance.expenses) {
      if (e.id == id) {
        expense = e;
        break;
      }
    }
    final resolved = expense;
    if (resolved == null) {
      return Center(
        child: TextButton(
          onPressed: () => handleBack(),
          style: TextButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BrandTokens.buttonBorderRadius,
            ),
          ),
          child: Text(context.tr('Wróć')),
        ),
      );
    }
    return ExpenseDetailView(
      expense: resolved,
      isReadOnly: isReadOnly,
      currentUserId: user?.id,
      members: members,
      children: children,
      onBack: () => handleBack(),
      onDispute: () => _showDisputeSheet(context, resolved),
      onAccept: () => _acceptExpense(context, resolved),
      onSettled: () async {
        try {
          await context.read<FinanceProvider>().updateExpenseStatus(
                resolved.id,
                ExpenseStatus.settled,
              );
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showTopSnackBar(
            SnackBar(
              content: Text(
                context.tr('Oznaczono jako rozliczone poza aplikacją.'),
              ),
              backgroundColor: BrandTokens.plus,
            ),
          );
        } catch (error) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showTopSnackBar(
            SnackBar(
              content: Text(
                context.tr(
                  financeStatusErrorMessage(
                    error,
                    fallback:
                        'Nie udało się oznaczyć wydatku jako rozliczonego.',
                  ),
                ),
              ),
              backgroundColor: BrandTokens.action,
            ),
          );
        }
      },
    );
  }

  Widget _buildExport(BuildContext context) {
    final exports = context.watch<ExportsProvider>();
    return ListView(
      padding: const EdgeInsets.all(BrandTokens.gutter),
      children: [
        TextButton.icon(
          onPressed: () => _goPane(_FinancePane.overview),
          icon: const Icon(Icons.arrow_back, size: 18),
          label: Text(context.tr('Przegląd')),
          style: TextButton.styleFrom(
            foregroundColor: BrandTokens.ink,
            minimumSize: const Size(44, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BrandTokens.buttonBorderRadius,
            ),
          ),
        ),
        Text(
          context.tr('Eksport PDF').toUpperCase(),
          style: BrandText.eyebrow.copyWith(color: BrandTokens.gold),
        ),
        const SizedBox(height: BrandTokens.space16),
        Text(
          context.tr(
            'Plik przyda się np. mediatorowi albo w rozmowie z drugim rodzicem.',
          ),
          style: BrandText.small.copyWith(color: BrandTokens.muted),
        ),
        const SizedBox(height: BrandTokens.space24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed:
                exports.isLoading ? null : () => _exportFinances(context),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(44, 48),
              backgroundColor: BrandTokens.action,
              foregroundColor: BrandTokens.actionFg,
              shape: RoundedRectangleBorder(
                borderRadius: BrandTokens.buttonBorderRadius,
              ),
            ),
            child: Text(context.tr('Przygotuj PDF')),
          ),
        ),
      ],
    );
  }

  void _addExpense(
    BuildContext context, {
    required bool ocrMode,
    ReceiptImageSource? autoLaunchSource,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: BrandTokens.paper,
      shape: const RoundedRectangleBorder(),
      builder: (_) => AddExpenseSheet(
        initialOcrMode: ocrMode,
        autoLaunchSource: autoLaunchSource,
      ),
    );
  }

  void _showDisputeSheet(BuildContext context, Expense expense) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: BrandTokens.paper,
      shape: const RoundedRectangleBorder(),
      builder: (_) => DisputeExpenseSheet(expense: expense),
    );
  }

  Future<void> _acceptExpense(BuildContext context, Expense expense) async {
    try {
      await context.read<FinanceProvider>().updateExpenseStatus(
            expense.id,
            ExpenseStatus.accepted,
          );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'Wydatek zaakceptowany. Saldo zostało zaktualizowane.',
            ),
          ),
          backgroundColor: BrandTokens.plus,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              financeStatusErrorMessage(
                error,
                fallback: 'Nie udało się zaakceptować wydatku.',
              ),
            ),
          ),
          backgroundColor: BrandTokens.action,
        ),
      );
    }
  }

  Future<void> _onRozliczPressed(
    BuildContext context,
    FinanceProvider finance,
    String? userId,
  ) async {
    if (userId == null) return;

    // Flag OFF / unknown → legacy list filter for per-expense settle.
    if (!finance.settleBatchEnabled) {
      setState(() {
        _listStatusFilter = ExpenseStatus.accepted;
        _settleFocus = true;
        _listChildId = null;
        _listCategory = null;
        _listPaidBy = userId;
      });
      _pushPane(_FinancePane.list);
      return;
    }

    final offline = context.read<OfflineSyncProvider>();
    if (!offline.isOnline) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'Rozliczenie wymaga połączenia z internetem. Spróbuj ponownie online.',
            ),
          ),
          backgroundColor: BrandTokens.action,
        ),
      );
      return;
    }

    final candidates = finance.acceptedUnsettledPaidBy(userId);
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Brak wydatków do rozliczenia.')),
          backgroundColor: BrandTokens.muted,
        ),
      );
      return;
    }

    final total = candidates.fold<double>(0, (sum, e) => sum + e.amount);
    final currency = candidates.first.currency;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: BrandTokens.paper,
        shape: const RoundedRectangleBorder(),
        title: Text(context.tr('Rozlicz'), style: BrandText.h2),
        content: Text(
          '${context.tr('Liczba wydatków')}: ${candidates.length}\n'
          '${context.tr('Suma')}: ${formatZloty(total, currency: currency)}\n\n'
          '${context.tr('Możesz to cofnąć przez 1 godzinę. Potem rozliczenie jest ostateczne.')}\n\n'
          '${context.tr('To tylko zapis w aplikacji — bez przelewu pieniędzy.')}',
          style: BrandText.body.copyWith(color: BrandTokens.ink),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.tr('Anuluj')),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: BrandTokens.action),
            child: Text(context.tr('Rozlicz')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      final ids = candidates.map((e) => e.id).toList();
      await context.read<FinanceProvider>().settleBatch(
            expenseIds: ids,
            idempotencyKey: const Uuid().v4(),
          );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Rozliczenie zapisane.')),
          backgroundColor: BrandTokens.plus,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      await context.read<FinanceProvider>().load(silent: true);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            context.tr(_settleBatchErrorMessage(error, finance.expenses)),
          ),
          backgroundColor: BrandTokens.action,
        ),
      );
    }
  }

  Future<void> _undoSettlement(
    BuildContext context,
    Settlement settlement,
  ) async {
    final offline = context.read<OfflineSyncProvider>();
    if (!offline.isOnline) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'Cofnięcie rozliczenia wymaga połączenia z internetem.',
            ),
          ),
          backgroundColor: BrandTokens.action,
        ),
      );
      return;
    }

    try {
      await context.read<FinanceProvider>().undoSettlement(settlement.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Rozliczenie cofnięte.')),
          backgroundColor: BrandTokens.plus,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      await context.read<FinanceProvider>().load(silent: true);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              _settleBatchErrorMessage(
                error,
                context.read<FinanceProvider>().expenses,
              ),
            ),
          ),
          backgroundColor: BrandTokens.action,
        ),
      );
    }
  }

  Future<void> _exportFinances(BuildContext context) async {
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, 1);
    final job = await context.read<ExportsProvider>().createExport(
          type: ExportType.finances,
          fromDate: from,
          toDate: now,
        );
    if (!context.mounted) return;
    if (job != null) {
      final saved = job.status == 'completed'
          ? await context.read<ExportsProvider>().saveExportAsPdf(
                job,
                languageCode: Localizations.localeOf(context).languageCode,
              )
          : false;
      if (!context.mounted) return;
      final provider = context.read<ExportsProvider>();
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            saved
                ? context.tr('Raport finansowy zapisany jako PDF.')
                : job.status == 'completed'
                    ? provider.error ?? context.tr('Nie udało się zapisać PDF.')
                    : context.tr(
                        'Raport finansowy dodany do kolejki eksportów.',
                      ),
          ),
          backgroundColor: saved || job.status != 'completed'
              ? BrandTokens.plus
              : BrandTokens.action,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Nie udało się wygenerować eksportu.')),
          backgroundColor: BrandTokens.action,
        ),
      );
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const _SectionHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    // Nad tytułem sekcji: zielona / brzoskwiniowa / zielona.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BrandTriLine(),
        const SizedBox(height: BrandTokens.space12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                title,
                style: BrandText.hero.copyWith(
                  color: BrandTokens.ink,
                  fontSize: 24,
                  fontWeight: FontWeight.w400,
                  fontVariations: const [
                    FontVariation('opsz', 24),
                    FontVariation('wght', 400),
                  ],
                  height: 1.15,
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: BrandTokens.space8),
      ],
    );
  }
}

String _settleBatchErrorMessage(Object error, List<Expense> expenses) {
  return settleBatchErrorMessage(
    error,
    expenses,
    fallbackMapper: financeStatusErrorMessage,
  );
}

bool _financeIsOnline(BuildContext context) {
  try {
    return context.watch<OfflineSyncProvider>().isOnline;
  } on ProviderNotFoundException {
    return true;
  }
}

class _SettlementUndoRow extends StatefulWidget {
  final Settlement settlement;
  final VoidCallback? onUndo;

  const _SettlementUndoRow({
    required this.settlement,
    required this.onUndo,
  });

  @override
  State<_SettlementUndoRow> createState() => _SettlementUndoRowState();
}

class _SettlementUndoRowState extends State<_SettlementUndoRow> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    if (!widget.settlement.isUndoAvailableAt(now)) {
      return const SizedBox.shrink();
    }
    final minutes = widget.settlement.minutesLeftAt(now);
    final label =
        '${context.tr('Rozliczenie z')} ${shortDatePl(widget.settlement.createdAt)} · ${formatZloty(widget.settlement.total, currency: widget.settlement.currency)}';
    final undoLabel =
        '${context.tr('Cofnij')} (${context.tr('zostało')} $minutes ${context.tr('min')})';

    return Semantics(
      label: '$label. $undoLabel',
      button: widget.onUndo != null,
      child: Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: BrandText.item.copyWith(color: BrandTokens.ink),
              ),
            ),
            if (widget.onUndo != null)
              TextButton(
                onPressed: widget.onUndo,
                style: TextButton.styleFrom(
                  foregroundColor: BrandTokens.action,
                  minimumSize: const Size(44, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BrandTokens.buttonBorderRadius,
                  ),
                ),
                child: Text(undoLabel, style: BrandText.small),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final bool showSettle;
  final bool settleEnabled;
  final bool isReadOnly;
  final VoidCallback onScan;
  final VoidCallback? onSettle;
  final VoidCallback onExport;

  const _QuickActions({
    required this.showSettle,
    this.settleEnabled = true,
    required this.isReadOnly,
    required this.onScan,
    required this.onSettle,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    // "Dodaj" lives in the header as text CTA — avoid a second entry here.
    final rows =
        <({String label, VoidCallback? onTap, bool action, bool enabled})>[
      if (!isReadOnly)
        (label: 'Skanuj paragon', onTap: onScan, action: false, enabled: true),
      if (!isReadOnly && showSettle)
        (
          label: 'Rozlicz',
          onTap: settleEnabled ? onSettle : null,
          action: false,
          enabled: settleEnabled,
        ),
      (label: 'Eksport PDF', onTap: onExport, action: false, enabled: true),
    ];
    return Column(
      children: [
        for (final row in rows)
          _FinanceActionRow(
            label: context.tr(row.label),
            enabled: row.enabled,
            action: row.action,
            onTap: row.onTap,
          ),
      ],
    );
  }
}

class _FinanceActionRow extends StatefulWidget {
  final String label;
  final bool enabled;
  final bool action;
  final VoidCallback? onTap;

  const _FinanceActionRow({
    required this.label,
    required this.enabled,
    required this.action,
    required this.onTap,
  });

  @override
  State<_FinanceActionRow> createState() => _FinanceActionRowState();
}

class _FinanceActionRowState extends State<_FinanceActionRow> {
  int _arrowPlay = 0;

  @override
  Widget build(BuildContext context) {
    final color = !widget.enabled
        ? BrandTokens.muted
        : (widget.action ? BrandTokens.action : BrandTokens.ink);
    return BrandListRowSurface(
      onTap: widget.onTap == null
          ? null
          : () {
              setState(() => _arrowPlay++);
              widget.onTap!();
            },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BrandTokens.space12,
            vertical: 14,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.label,
                  // Jak wiersze menu na Start (DashboardNavRow).
                  style: BrandText.hero.copyWith(
                    color: color,
                    fontSize: 24,
                    fontWeight: FontWeight.w400,
                    fontVariations: const [
                      FontVariation('opsz', 24),
                      FontVariation('wght', 400),
                    ],
                    height: 1.15,
                  ),
                ),
              ),
              const SizedBox(width: BrandTokens.space8),
              AnimatedForwardArrow(
                color: color,
                playToken: _arrowPlay,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WhoPaidBar extends StatelessWidget {
  final double paidByA;
  final double paidByB;

  const _WhoPaidBar({required this.paidByA, required this.paidByB});

  @override
  Widget build(BuildContext context) {
    final total = paidByA + paidByB;
    if (total <= 0) return const SizedBox.shrink();
    return SizedBox(
      height: 3,
      child: Row(
        children: [
          Expanded(
            flex: (paidByA * 1000).round().clamp(1, 100000),
            child: const ColoredBox(color: BrandTokens.parentA),
          ),
          const SizedBox(width: 4),
          Expanded(
            flex: (paidByB * 1000).round().clamp(1, 100000),
            child: const ColoredBox(color: BrandTokens.parentB),
          ),
        ],
      ),
    );
  }
}

class _DotLegend extends StatelessWidget {
  final Color color;
  final String label;
  final double amount;

  const _DotLegend({
    required this.color,
    required this.label,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DataDot(color: color, size: 8),
        const SizedBox(width: 6),
        Text(label, style: BrandText.small.copyWith(color: BrandTokens.ink)),
        const SizedBox(width: 6),
        Text(
          formatZloty(amount),
          style: BrandText.item.copyWith(color: BrandTokens.ink, fontSize: 16),
        ),
      ],
    );
  }
}

class _FilterDropdown<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<(T, String)> items;
  final ValueChanged<T> onChanged;

  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: BrandTokens.tap,
          minWidth: BrandTokens.tap,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          border: Border.all(color: BrandTokens.olive),
          color: BrandTokens.paper,
          borderRadius: BrandTokens.buttonBorderRadius,
        ),
        child: IntrinsicWidth(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: BrandTokens.tap),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                value: value,
                isDense: false,
                isExpanded: true,
                items: [
                  for (final item in items)
                    DropdownMenuItem<T>(
                      value: item.$1,
                      child: Text(item.$2, style: BrandText.small),
                    ),
                ],
                onChanged: (v) {
                  if (v != null || items.any((e) => e.$1 == null)) {
                    onChanged(v as T);
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
