import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/repositories/finance_repository.dart';
import '../features/finance/finance_view_math.dart';
import '../models/models.dart';
import '../services/receipt_attachment_service.dart';
import '../l10n/demo_copy.dart';

/// Net debt between two parents after accepted (unpaid) expenses.
class ParentNetBalance {
  final String debtorId;
  final String debtorName;
  final String creditorId;
  final String creditorName;
  final double amount;

  const ParentNetBalance({
    required this.debtorId,
    required this.debtorName,
    required this.creditorId,
    required this.creditorName,
    required this.amount,
  });
}

class FinanceProvider extends ChangeNotifier {
  final FinanceRepository _repository;

  FinanceProvider({required FinanceRepository repository})
      : _repository = repository;

  final List<Expense> _expenses = [];
  final List<Settlement> _settlements = [];
  /// null = unknown / not loaded; false = flag OFF (404); true = feature available.
  bool? _settleBatchEnabled;
  bool _isLoading = false;
  String? _error;
  bool _loadedFromApi = false;
  int _loadGeneration = 0;
  DateTime? _lastSyncedAt;

  List<Expense> get expenses => _expenses;
  List<Settlement> get settlements => List.unmodifiable(_settlements);
  bool get settleBatchEnabled => _settleBatchEnabled == true;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get loadedFromApi => _loadedFromApi;
  DateTime? get lastSyncedAt => _lastSyncedAt;

  /// Accepted expenses the viewer paid — candidates for settle-batch (payer-only).
  /// Single-currency only (backend rejects mixed currencies with 409).
  List<Expense> acceptedUnsettledPaidBy(String userId) {
    final all = _expenses
        .where(
          (e) =>
              e.status == ExpenseStatus.accepted && e.paidBy.trim() == userId.trim(),
        )
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    if (all.isEmpty) return all;
    final currency = all.first.currency;
    return all.where((e) => e.currency == currency).toList();
  }

  /// Settlements still within the 1-hour undo window (server expiry).
  List<Settlement> undoableSettlements({DateTime? now}) {
    final clock = now ?? DateTime.now();
    return _settlements
        .where((s) => s.isUndoAvailableAt(clock))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  bool canRespondToExpense(Expense expense, String userId) {
    return expense.status == ExpenseStatus.pending && expense.paidBy != userId;
  }

  bool isAwaitingOtherParent(Expense expense, String userId) {
    return expense.status == ExpenseStatus.pending && expense.paidBy == userId;
  }

  /// Who-paid charts: accepted ∪ settled (full amount).
  bool _countsTowardPaidBalance(Expense expense) {
    return expense.status == ExpenseStatus.accepted ||
        expense.status == ExpenseStatus.settled;
  }

  /// Signed saldo: accepted only (settled drops out of open balance).
  bool _countsTowardSaldo(Expense expense) {
    return expense.status == ExpenseStatus.accepted;
  }

  int get acceptedCount =>
      _expenses.where((e) => e.status == ExpenseStatus.accepted).length;

  int get pendingCount =>
      _expenses.where((e) => e.status == ExpenseStatus.pending).length;

  int get disputedCount =>
      _expenses.where((e) => e.status == ExpenseStatus.disputed).length;

  int get settledCount =>
      _expenses.where((e) => e.status == ExpenseStatus.settled).length;

  double get totalPending {
    return _expenses
        .where((e) => e.status == ExpenseStatus.pending)
        .fold(0.0, (sum, e) => sum + e.amountDue);
  }

  /// Pending expenses the viewer can accept/dispute (same rule as Finanse meta).
  List<Expense> actionablePendingExpenses(String userId) {
    return _expenses
        .where((e) => canRespondToExpense(e, userId))
        .toList();
  }

  int actionablePendingCount(String userId) =>
      actionablePendingExpenses(userId).length;

  double actionablePendingTotal(String userId) {
    return actionablePendingExpenses(userId)
        .fold(0.0, (sum, e) => sum + e.amountDue);
  }

  /// Pending share awaiting reimbursement for expenses the user paid.
  double pendingRefundForUser(String userId) {
    return _expenses
        .where((e) => e.status == ExpenseStatus.pending && e.paidBy == userId)
        .fold(0.0, (sum, e) => sum + e.amountDue);
  }

  double get totalThisMonth {
    final now = DateTime.now();
    return _expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  Map<String, double> get categoryTotals {
    final Map<String, double> totals = {};
    for (final e in _expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    return totals;
  }

  Map<String, double> categoryTotalsInRange(
    DateTime from,
    DateTime to, {
    String? childId,
  }) {
    final Map<String, double> totals = {};
    for (final e in expensesInRange(from, to, childId: childId)) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    return totals;
  }

  List<Expense> expensesInRange(
    DateTime from,
    DateTime to, {
    String? childId,
  }) {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day, 23, 59, 59);
    return _expenses
        .where((e) {
          if (e.date.isBefore(start) || e.date.isAfter(end)) {
            return false;
          }
          if (childId == null) {
            return true;
          }
          // Empty childIds = „wszystkie dzieci” on create → include for every child.
          return e.childIds.isEmpty || e.childIds.contains(childId);
        })
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<Expense> filteredExpenses(ExpenseStatus? status) {
    if (status == null) {
      return List<Expense>.from(_expenses);
    }
    return _expenses.where((e) => e.status == status).toList();
  }

  /// Paid totals per parent for saldo / „Kto zapłacił”.
  ///
  /// Uses full [Expense.amount] (not amountDue / splitRatio).
  /// Example: Kinga 500 + Łukasz 1100 → (500, 1100), saldo 600.
  ({double paidByA, double paidByB}) paidTotalsForParents({
    required String parentAId,
    required String parentBId,
    DateTime? from,
    DateTime? to,
    String? childId,
  }) {
    final idA = parentAId.trim();
    final idB = parentBId.trim();
    final List<Expense> base = from != null && to != null
        ? expensesInRange(from, to, childId: childId)
        : List<Expense>.from(_expenses);

    var paidByA = 0.0;
    var paidByB = 0.0;
    for (final expense in base) {
      if (!_countsTowardPaidBalance(expense)) {
        continue;
      }
      if (childId != null &&
          from == null &&
          expense.childIds.isNotEmpty &&
          !expense.childIds.contains(childId)) {
        continue;
      }
      // Compare via == (value equality). Avoid relying on identical refs.
      final payer = expense.paidBy.trim();
      if (payer == idA) {
        paidByA += expense.amount;
      } else if (payer == idB) {
        paidByB += expense.amount;
      }
    }
    return (paidByA: paidByA, paidByB: paidByB);
  }

  /// Positive = parent B owes parent A (open saldo on accepted only).
  ///
  /// Each accepted expense contributes `amount * splitRatio` (other parent's
  /// share): + when A paid, − when B paid. Settled expenses are excluded.
  double netBalanceParentBOwesParentA({
    required String parentAId,
    required String parentBId,
    DateTime? from,
    DateTime? to,
    String? childId,
    String? currency,
  }) {
    return signedBalanceForUser(
      userId: parentAId,
      parentAId: parentAId,
      parentBId: parentBId,
      from: from,
      to: to,
      childId: childId,
      currency: currency,
    );
  }

  ParentNetBalance? netBalanceBetweenParents({
    required String parentAId,
    required String parentBId,
    required String parentAName,
    required String parentBName,
    DateTime? from,
    DateTime? to,
    String? childId,
  }) {
    final net = netBalanceParentBOwesParentA(
      parentAId: parentAId,
      parentBId: parentBId,
      from: from,
      to: to,
      childId: childId,
    );
    if (net.abs() < 0.01) {
      return null;
    }
    if (net > 0) {
      return ParentNetBalance(
        debtorId: parentBId,
        debtorName: parentBName,
        creditorId: parentAId,
        creditorName: parentAName,
        amount: net,
      );
    }
    return ParentNetBalance(
      debtorId: parentAId,
      debtorName: parentAName,
      creditorId: parentBId,
      creditorName: parentBName,
      amount: -net,
    );
  }

  String balanceHeadline({
    required String parentAId,
    required String parentBId,
    required String parentAName,
    required String parentBName,
    String currencyCode = 'PLN',
    DateTime? from,
    DateTime? to,
    String? childId,
  }) {
    final balance = netBalanceBetweenParents(
      parentAId: parentAId,
      parentBId: parentBId,
      parentAName: parentAName,
      parentBName: parentBName,
      from: from,
      to: to,
      childId: childId,
    );
    if (balance == null) {
      return 'Saldo';
    }
    final debtorFirst = balance.debtorName.split(' ').first;
    final creditorFirst = balance.creditorName.split(' ').first;
    return '$debtorFirst winien $creditorFirst: ${balance.amount.toStringAsFixed(0)} $currencyCode';
  }

  /// Signed amount from the viewer's perspective (positive = other owes viewer).
  ///
  /// Only [ExpenseStatus.accepted]; effect = amount × splitRatio per expense.
  double signedBalanceForUser({
    required String userId,
    required String parentAId,
    required String parentBId,
    DateTime? from,
    DateTime? to,
    String? childId,
    String? currency,
  }) {
    final id = userId.trim();
    if (id != parentAId.trim() && id != parentBId.trim()) {
      return 0;
    }

    final List<Expense> base = from != null && to != null
        ? expensesInRange(from, to, childId: childId)
        : List<Expense>.from(_expenses);

    var sum = 0.0;
    for (final expense in base) {
      if (!_countsTowardSaldo(expense)) {
        continue;
      }
      if (currency != null &&
          expense.currency.trim().toUpperCase() !=
              currency.trim().toUpperCase()) {
        continue;
      }
      if (childId != null &&
          from == null &&
          expense.childIds.isNotEmpty &&
          !expense.childIds.contains(childId)) {
        continue;
      }
      final share = roundToGrosze(expense.amount * expense.splitRatio);
      sum += expense.paidBy.trim() == id ? share : -share;
    }
    return roundToGrosze(sum);
  }

  Future<void> load({bool silent = false}) async {
    final generation = ++_loadGeneration;

    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final items = await _repository.getExpenses();
      if (generation != _loadGeneration) {
        return;
      }
      _expenses
        ..clear()
        ..addAll(items);
      await _refreshSettlementsQuiet();
      _loadedFromApi = true;
      _lastSyncedAt = DateTime.now();
      _error = null;
    } catch (error) {
      if (generation != _loadGeneration) {
        return;
      }
      if (!silent) {
        _error = error.toString();
      }
      if (_expenses.isEmpty) {
        _loadedFromApi = false;
      }
    } finally {
      if (generation != _loadGeneration) {
        return;
      }
      if (!silent) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }

  @visibleForTesting
  void debugReplaceExpenses(List<Expense> items) {
    _expenses
      ..clear()
      ..addAll(items);
    _loadedFromApi = true;
    _error = null;
    notifyListeners();
  }

  @visibleForTesting
  void debugReplaceSettlements(List<Settlement> items, {bool? batchEnabled}) {
    _settlements
      ..clear()
      ..addAll(items);
    if (batchEnabled != null) {
      _settleBatchEnabled = batchEnabled;
    }
    notifyListeners();
  }

  void initializeSampleData() {
    _expenses.clear();
    _loadedFromApi = false;
    _error = null;
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'exp_001',
        title: 'Wizyta u dentysty – Zosia',
        amount: 280.0,
        category: 'Zdrowie',
        childIds: const ['child_001'],
        paidBy: 'user_demo_parent_a',
        splitRatio: 0.5,
        date: now.subtract(const Duration(days: 1)),
        status: ExpenseStatus.pending,
        note: 'Plombowanie 2 zębów',
        hash: 'sha256_exp001',
      ),
      Expense(
        id: 'exp_002',
        title: 'Podręczniki szkolne',
        amount: 340.0,
        category: 'Szkoła',
        childIds: const ['child_001'],
        paidBy: 'user_demo_parent_a',
        splitRatio: 0.5,
        date: now.subtract(const Duration(days: 8)),
        status: ExpenseStatus.accepted,
        hash: 'sha256_exp002',
      ),
      Expense(
        id: 'exp_003',
        title: 'Treningi pływania – Tomek (marzec)',
        amount: 180.0,
        category: 'Zajęcia',
        childIds: const ['child_002'],
        paidBy: 'user_demo_parent_b',
        splitRatio: 0.5,
        date: now.subtract(const Duration(days: 12)),
        status: ExpenseStatus.settled,
        hash: 'sha256_exp003',
      ),
      Expense(
        id: 'exp_004',
        title: 'Zimowe buty – Zosia',
        amount: 199.0,
        category: 'Ubrania',
        childIds: const ['child_001'],
        paidBy: 'user_demo_parent_a',
        splitRatio: 0.5,
        date: now.subtract(const Duration(days: 15)),
        status: ExpenseStatus.disputed,
        note: 'Spór: kwota powyżej limitu uzgodnionego',
        hash: 'sha256_exp004',
      ),
      Expense(
        id: 'exp_005',
        title: 'Wycieczka szkolna',
        amount: 120.0,
        category: 'Szkoła',
        childIds: const ['child_002'],
        paidBy: 'user_demo_parent_a',
        splitRatio: 0.5,
        date: now.subtract(const Duration(days: 20)),
        status: ExpenseStatus.accepted,
        hash: 'sha256_exp005',
      ),
      Expense(
        id: 'exp_006',
        title: 'Leki – Tomek (infekcja)',
        amount: 67.50,
        category: 'Zdrowie',
        childIds: const ['child_002'],
        paidBy: 'user_demo_parent_b',
        splitRatio: 0.5,
        date: now.subtract(const Duration(days: 5)),
        status: ExpenseStatus.pending,
        hash: 'sha256_exp006',
      ),
    ]);
    notifyListeners();
  }

  /// Updates only the original demo expense ids. Expenses added in the session stay.
  void localizeDemoSeed(String languageCode) {
    var changed = false;
    for (var i = 0; i < _expenses.length; i++) {
      final expense = _expenses[i];
      if (!DemoCopy.isDemoExpense(expense.id)) {
        continue;
      }
      final title = DemoCopy.expenseTitle(expense.id, languageCode);
      final note = DemoCopy.expenseNote(expense.id, languageCode) ?? expense.note;
      if (expense.title == title && expense.note == note) {
        continue;
      }
      _expenses[i] = Expense(
        id: expense.id,
        title: title,
        amount: expense.amount,
        currency: expense.currency,
        category: expense.category,
        childIds: expense.childIds,
        paidBy: expense.paidBy,
        splitRatio: expense.splitRatio,
        date: expense.date,
        receiptUrl: expense.receiptUrl,
        hasReceipt: expense.hasReceipt,
        status: expense.status,
        note: note,
        hash: expense.hash,
      );
      changed = true;
    }
    if (changed) {
      notifyListeners();
    }
  }

  void clear() {
    _expenses.clear();
    _error = null;
    _isLoading = false;
    _loadedFromApi = false;
    notifyListeners();
  }

  Future<ReceiptParseResult> parseReceipt({
    required String contentBase64,
    required String mimeType,
  }) {
    return _repository.parseReceipt(
      contentBase64: contentBase64,
      mimeType: mimeType,
    );
  }

  Future<Map<String, dynamic>?> getReceipt(String expenseId) async {
    try {
      return await _repository.getReceipt(expenseId);
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return null;
    }
  }

  Future<void> addExpense(
    Expense expense, {
    String? receiptContentBase64,
    String? receiptMimeType,
  }) async {
    try {
      final created = await _repository.createExpense(
        expense,
        receiptContentBase64: receiptContentBase64,
        receiptMimeType: receiptMimeType,
      );
      _expenses.insert(0, created);
      notifyListeners();
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateExpenseStatus(
    String expenseId,
    ExpenseStatus status, {
    String? note,
  }) async {
    try {
      final updated = await _repository.updateExpenseStatus(
        expenseId: expenseId,
        status: status,
        note: note,
      );
      final index = _expenses.indexWhere((e) => e.id == expenseId);
      if (index >= 0) {
        _expenses[index] = updated;
      }
      notifyListeners();
      await load(silent: true);
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> _refreshSettlementsQuiet() async {
    try {
      final list = await _repository.listSettlements();
      if (list == null) {
        _settleBatchEnabled = false;
        _settlements.clear();
      } else {
        _settleBatchEnabled = true;
        _settlements
          ..clear()
          ..addAll(list);
      }
    } catch (_) {
      // Keep previous settlement state on transient errors.
    }
  }

  Future<Settlement> settleBatch({
    required List<String> expenseIds,
    required String idempotencyKey,
  }) async {
    final settlement = await _repository.settleBatch(
      expenseIds: expenseIds,
      idempotencyKey: idempotencyKey,
    );
    _settleBatchEnabled = true;
    await load(silent: true);
    return settlement;
  }

  Future<Settlement> undoSettlement(String settlementId) async {
    final settlement = await _repository.undoSettlement(settlementId);
    await load(silent: true);
    return settlement;
  }
}
