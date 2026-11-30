import 'package:flutter/material.dart';

import '../theme/brand_tokens.dart';
import 'enums.dart';

class Expense {
  final String id;
  final String title;
  final double amount;
  final String currency;
  final String category;
  final List<String> childIds;
  final String paidBy;
  final double splitRatio;
  final DateTime date;
  final String? receiptUrl;
  final bool hasReceipt;
  final ExpenseStatus status;
  final String? note;
  final String hash;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    this.currency = 'PLN',
    required this.category,
    this.childIds = const [],
    required this.paidBy,
    required this.splitRatio,
    required this.date,
    this.receiptUrl,
    this.hasReceipt = false,
    required this.status,
    this.note,
    required this.hash,
  });

  double get amountDue => amount * splitRatio;

  /// Presentation colour only. Sporny (disputed) matches pending (warn), not error.
  Color get statusColor {
    switch (status) {
      case ExpenseStatus.pending:
      case ExpenseStatus.disputed:
        return BrandTokens.warn;
      case ExpenseStatus.accepted:
        return BrandTokens.brand;
      case ExpenseStatus.settled:
        return BrandTokens.muted;
    }
  }

  String get statusLabel {
    switch (status) {
      case ExpenseStatus.pending:
        return 'Oczekuje';
      case ExpenseStatus.accepted:
        return 'Zaakceptowany';
      case ExpenseStatus.disputed:
        return 'Sporny';
      case ExpenseStatus.settled:
        return 'Rozliczony';
    }
  }

  IconData get categoryIcon {
    switch (category) {
      case 'Szkoła':
        return Icons.school;
      case 'Zdrowie':
        return Icons.medical_services;
      case 'Zajęcia':
        return Icons.sports;
      case 'Ubrania':
        return Icons.checkroom;
      case 'Jedzenie':
        return Icons.restaurant;
      case 'Transport':
        return Icons.directions_car;
      default:
        return Icons.receipt_long;
    }
  }
}

/// Stage 5e batch settle record (server). Undo window = 60 minutes from [createdAt].
class Settlement {
  final String id;
  final String workspaceId;
  final String createdById;
  final DateTime createdAt;
  final List<String> expenseIds;
  final double total;
  final String currency;
  final DateTime? undoneAt;
  final String? undoneById;
  final DateTime undoExpiresAt;

  const Settlement({
    required this.id,
    required this.workspaceId,
    required this.createdById,
    required this.createdAt,
    required this.expenseIds,
    required this.total,
    this.currency = 'PLN',
    this.undoneAt,
    this.undoneById,
    required this.undoExpiresAt,
  });

  bool get isUndone => undoneAt != null;

  bool isUndoAvailableAt(DateTime now) {
    if (isUndone) return false;
    return !now.isAfter(undoExpiresAt);
  }

  int minutesLeftAt(DateTime now) {
    if (!isUndoAvailableAt(now)) return 0;
    final ms = undoExpiresAt.difference(now).inMilliseconds;
    return (ms / 60000).ceil().clamp(0, 60);
  }
}
