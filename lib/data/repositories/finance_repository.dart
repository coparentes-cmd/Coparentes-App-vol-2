import 'dart:async';

import '../../models/models.dart';
import '../../services/receipt_attachment_service.dart';
import '../api/app_api_client.dart';
import '../local/offline_store.dart';
import '../serializers/finance_serializers.dart';

class FinanceRepository {
  final AppApiClient _apiClient;
  final OfflineStore _offlineStore;

  FinanceRepository({
    required AppApiClient apiClient,
    required OfflineStore offlineStore,
  })  : _apiClient = apiClient,
        _offlineStore = offlineStore;

  Future<List<Expense>> getExpenses() async {
    await _offlineStore.runExclusivePendingSync(syncPendingActions);

    try {
      final payload = await _apiClient.getJson('/finances/expenses');
      final expenses = (payload['expenses'] as List<dynamic>)
          .map(
            (item) => expenseFromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
      await _saveExpenses(expenses);
      return expenses;
    } catch (error) {
      final cached = _getCachedExpenses();
      if (cached.isNotEmpty) {
        return cached;
      }
      rethrow;
    }
  }

  Future<ReceiptParseResult> parseReceipt({
    required String contentBase64,
    required String mimeType,
  }) async {
    final payload = await _apiClient.postJson(
      '/finances/receipts/parse',
      {
        'contentBase64': contentBase64,
        'mimeType': mimeType,
      },
      timeout: const Duration(seconds: 90),
    );
    return ReceiptParseResult.fromJson(
      Map<String, dynamic>.from(payload as Map),
    );
  }

  Future<Map<String, dynamic>> getReceipt(String expenseId) async {
    final payload = await _apiClient.getJson('/finances/expenses/$expenseId/receipt');
    return Map<String, dynamic>.from(payload as Map);
  }

  Future<Expense> createExpense(
    Expense expense, {
    String? receiptContentBase64,
    String? receiptMimeType,
  }) async {
    final now = DateTime.now();
    final clientExpenseId = expense.id.startsWith('local_')
        ? expense.id
        : 'local_exp_${now.microsecondsSinceEpoch}';
    final body = <String, dynamic>{
      'title': expense.title,
      'amount': expense.amount,
      'currency': expense.currency,
      'category': expense.category,
      'childIds': expense.childIds,
      'splitRatio': expense.splitRatio,
      'date': expenseDateToApi(expense.date),
      'receiptUrl': expense.receiptUrl,
      'note': expense.note,
      'clientExpenseId': clientExpenseId,
    };
    if (receiptContentBase64 != null) {
      body['receiptContentBase64'] = receiptContentBase64;
      body['receiptMimeType'] = receiptMimeType ?? 'image/jpeg';
    }

    try {
      // paidBy / status are server-enforced (requester + pending); do not send.
      final payload = await _apiClient.postJson(
        '/finances/expenses',
        body,
        timeout: receiptContentBase64 != null
            ? AppApiClient.uploadTimeout
            : null,
      );
      final created = expenseFromJson(payload);
      await _upsertExpense(created);
      return created;
    } on TimeoutException {
      // May already exist server-side — refresh, do not queue a duplicate.
      try {
        await getExpenses();
      } catch (_) {}
      throw const AmbiguousWriteException();
    } catch (error) {
      if (!_apiClient.isNetworkError(error)) {
        rethrow;
      }

      final local = Expense(
        id: clientExpenseId,
        title: expense.title,
        amount: expense.amount,
        currency: expense.currency,
        category: expense.category,
        childIds: expense.childIds,
        paidBy: expense.paidBy,
        splitRatio: expense.splitRatio,
        date: expense.date,
        receiptUrl: expense.receiptUrl,
        hasReceipt: expense.hasReceipt || receiptContentBase64 != null,
        status: expense.status,
        note: expense.note,
        hash: 'pending_${now.microsecondsSinceEpoch}',
      );
      await _upsertExpense(local);
      await _offlineStore.appendPendingAction({
        'type': 'finances.createExpense',
        'createdAt': now.toIso8601String(),
        'payload': {
          'clientExpenseId': local.id,
          'title': local.title,
          'amount': local.amount,
          'currency': local.currency,
          'category': local.category,
          'childIds': local.childIds,
          'splitRatio': local.splitRatio,
          'date': expenseDateToApi(local.date),
          'receiptUrl': local.receiptUrl,
          if (receiptContentBase64 != null)
            'receiptContentBase64': receiptContentBase64,
          if (receiptMimeType != null) 'receiptMimeType': receiptMimeType,
          'note': local.note,
        },
      });
      return local;
    }
  }

  Future<Expense> updateExpenseStatus({
    required String expenseId,
    required ExpenseStatus status,
    String? note,
  }) async {
    try {
      final body = <String, dynamic>{
        'status': expenseStatusToApi(status),
      };
      if (note != null) {
        body['note'] = note;
      }
      final payload = await _apiClient.postJson(
        '/finances/expenses/$expenseId/status',
        body,
      );
      final updated = expenseFromJson(payload);
      await _upsertExpense(updated);
      return updated;
    } catch (error) {
      if (!_apiClient.isNetworkError(error)) {
        rethrow;
      }

      final cached = _getCachedExpenses();
      final index = cached.indexWhere((e) => e.id == expenseId);
      if (index < 0) {
        rethrow;
      }

      final existing = cached[index];
      final optimistic = Expense(
        id: existing.id,
        title: existing.title,
        amount: existing.amount,
        currency: existing.currency,
        category: existing.category,
        childIds: existing.childIds,
        paidBy: existing.paidBy,
        splitRatio: existing.splitRatio,
        date: existing.date,
        receiptUrl: existing.receiptUrl,
        hasReceipt: existing.hasReceipt,
        status: status,
        note: note ?? existing.note,
        hash: existing.hash,
      );
      cached[index] = optimistic;
      await _saveExpenses(cached);

      await _offlineStore.appendPendingAction({
        'type': 'finances.updateExpenseStatus',
        'createdAt': DateTime.now().toIso8601String(),
        'payload': {
          'expenseId': expenseId,
          'status': expenseStatusToApi(status),
          if (note != null) 'note': note,
        },
      });
      return optimistic;
    }
  }

  Future<void> syncPendingActions() async {
    final actions = await _offlineStore.ensurePendingActionIds();
    if (actions.isEmpty) {
      return;
    }

    final cached = _getCachedExpenses();
    final handledActionIds = <String>{};
    final localExpenseIdMap = Map<String, String>.from(
      _offlineStore.getFinanceExpenseIdMap(),
    );
    var networkFailed = false;

    for (final action in actions) {
      final type = action['type'] as String? ?? '';
      if (!type.startsWith('finances.')) {
        continue;
      }

      final actionId = action['actionId'] as String? ?? '';
      if (actionId.isEmpty) {
        continue;
      }

      if (networkFailed) {
        break;
      }

      try {
        switch (type) {
          case 'finances.createExpense':
            final payload = Map<String, dynamic>.from(action['payload'] as Map);
            final hasReceipt = payload['receiptContentBase64'] != null;
            final response = await _apiClient.postJson(
              '/finances/expenses',
              {
                'title': payload['title'],
                'amount': payload['amount'],
                'currency': payload['currency'],
                'category': payload['category'],
                'childIds': payload['childIds'],
                'splitRatio': payload['splitRatio'],
                'date': payload['date'],
                'receiptUrl': payload['receiptUrl'],
                'receiptContentBase64': payload['receiptContentBase64'],
                'receiptMimeType': payload['receiptMimeType'],
                'note': payload['note'],
                'clientExpenseId': payload['clientExpenseId'],
              },
              timeout: hasReceipt ? AppApiClient.uploadTimeout : null,
            );
            final created = expenseFromJson(response);
            final clientId = payload['clientExpenseId'] as String;
            localExpenseIdMap[clientId] = created.id;
            _replaceExpenseId(cached, clientId, created);
            handledActionIds.add(actionId);
            break;
          case 'finances.updateExpenseStatus':
            final payload = Map<String, dynamic>.from(action['payload'] as Map);
            var expenseId = payload['expenseId'] as String;
            expenseId = localExpenseIdMap[expenseId] ?? expenseId;
            final statusBody = <String, dynamic>{
              'status': payload['status'],
            };
            if (payload['note'] != null) {
              statusBody['note'] = payload['note'];
            }
            final response = await _apiClient.postJson(
              '/finances/expenses/$expenseId/status',
              statusBody,
            );
            final updated = expenseFromJson(response);
            _replaceExpenseId(cached, expenseId, updated);
            handledActionIds.add(actionId);
            break;
          default:
            break;
        }
      } on ApiException catch (error) {
        if (error.statusCode >= 500) {
          networkFailed = true;
        } else {
          handledActionIds.add(actionId);
        }
      } catch (_) {
        networkFailed = true;
      }
    }

    await _saveExpenses(cached);
    await _offlineStore.saveFinanceExpenseIdMap(localExpenseIdMap);
    await _offlineStore.removeHandledPendingActions(handledActionIds);
  }

  /// Stage 5e: list settlements. Returns null when flag OFF (404).
  Future<List<Settlement>?> listSettlements() async {
    try {
      final payload = await _apiClient.getJson('/finances/settlements');
      final raw = payload['settlements'] as List<dynamic>? ?? const [];
      return raw
          .map(
            (item) =>
                settlementFromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } on ApiException catch (error) {
      if (error.statusCode == 404) {
        return null;
      }
      rethrow;
    }
  }

  /// Stage 5e batch settle. Not queued offline — caller must be online.
  Future<Settlement> settleBatch({
    required List<String> expenseIds,
    required String idempotencyKey,
  }) async {
    final payload = await _apiClient.postJson(
      '/finances/settle-batch',
      {'expenseIds': expenseIds},
      extraHeaders: {'Idempotency-Key': idempotencyKey},
    );
    return settlementFromJson(payload);
  }

  Future<Settlement> undoSettlement(String settlementId) async {
    final payload = await _apiClient.postJson(
      '/finances/settlements/$settlementId/undo',
      const {},
    );
    return settlementFromJson(payload);
  }

  List<Expense> _getCachedExpenses() {
    return _offlineStore
        .getFinancesExpenses()
        .map(expenseFromJson)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> _saveExpenses(List<Expense> expenses) {
    return _offlineStore.saveFinancesExpenses(
      expenses.map(expenseToJson).toList(),
    );
  }

  Future<void> _upsertExpense(Expense expense) async {
    final cached = _getCachedExpenses();
    final index = cached.indexWhere((e) => e.id == expense.id);
    if (index >= 0) {
      cached[index] = expense;
    } else {
      cached.insert(0, expense);
    }
    cached.sort((a, b) => b.date.compareTo(a.date));
    await _saveExpenses(cached);
  }

  void _replaceExpenseId(List<Expense> expenses, String oldId, Expense replacement) {
    final index = expenses.indexWhere((e) => e.id == oldId);
    if (index >= 0) {
      expenses[index] = replacement;
    } else {
      expenses.insert(0, replacement);
    }
  }
}
