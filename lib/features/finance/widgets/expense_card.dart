import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../models/models.dart';
import '../../../../providers/app_provider.dart';
import '../../../../services/receipt_attachment_service.dart';
import '../../../../theme/app_theme.dart';
import '../../../../theme/brand_tokens.dart';
import '../../../../widgets/common_widgets.dart';
import '../finance_view_math.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';

class ExpenseCard extends StatefulWidget {
  final Expense expense;
  final bool isReadOnly;
  final String? currentUserId;
  final FinanceProvider finance;
  final List<AppUser> members;
  final List<ChildProfile> children;
  final bool highlightExpanded;
  final VoidCallback onDispute;
  final Future<void> Function() onAccept;
  final VoidCallback onSettled;

  const ExpenseCard({
    required this.expense,
    required this.isReadOnly,
    required this.currentUserId,
    required this.finance,
    required this.members,
    required this.children,
    this.highlightExpanded = false,
    required this.onDispute,
    required this.onAccept,
    required this.onSettled,
  });

  @override
  State<ExpenseCard> createState() => ExpenseCardState();
}

class ExpenseCardState extends State<ExpenseCard> {
  late bool _showDetails;

  @override
  void initState() {
    super.initState();
    _showDetails = widget.highlightExpanded;
  }

  @override
  void didUpdateWidget(ExpenseCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.highlightExpanded && !oldWidget.highlightExpanded) {
      _showDetails = true;
    }
  }

  String _memberName(String userId) {
    for (final m in widget.members) {
      if (m.id == userId) return m.name.split(' ').first;
    }
    return 'Rodzic';
  }

  List<String> _childNames(List<String> childIds) {
    return childIds
        .map((id) {
          for (final c in widget.children) {
            if (c.id == id) return c.name.split(' ').first;
          }
          return null;
        })
        .whereType<String>()
        .toList();
  }

  String _splitLabel(double ratio) {
    final pct = (ratio * 100).round();
    return '$pct/${100 - pct}';
  }

  Future<void> _showReceipt(BuildContext context, String expenseId) async {
    final data = await context.read<FinanceProvider>().getReceipt(expenseId);
    if (!context.mounted) return;
    if (data == null) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Nie udało się pobrać paragonu.')),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final contentBase64 = data['contentBase64'] as String?;
    if (contentBase64 == null || contentBase64.isEmpty) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Brak zapisanego paragonu.')),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }

    final bytes = decodeReceiptBase64(contentBase64);
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(context.tr('Paragon')),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Flexible(
              child: InteractiveViewer(
                child: Image.memory(bytes, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _otherParentName(String payerId) {
    for (final m in widget.members) {
      if (m.id != payerId &&
          (m.role == UserRole.parentA || m.role == UserRole.parentB)) {
        return m.name.split(' ').first;
      }
    }
    return 'drugiego rodzica';
  }

  @override
  Widget build(BuildContext context) {
    final expense = widget.expense;
    final currencyCode = context.watch<AppProvider>().currencyCode;
    final payerName = context.tr(_memberName(expense.paidBy));
    final childNames = _childNames(expense.childIds);
    final childLabel = childNames.isEmpty ? '' : ' · ${childNames.join(', ')}';
    final otherShare = expense.amountDue;
    final userId = widget.currentUserId;
    final canRespond = !widget.isReadOnly &&
        userId != null &&
        widget.finance.canRespondToExpense(expense, userId);
    final awaitingOther = !widget.isReadOnly &&
        userId != null &&
        widget.finance.isAwaitingOtherParent(expense, userId);
    final otherParentName = context.tr(_otherParentName(expense.paidBy));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.softShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: expense.statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    expense.categoryIcon,
                    color: expense.statusColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        expense.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        '${expense.date.day}.${expense.date.month}.${expense.date.year}'
                        ' · ${context.tr(expense.category)}'
                        '$childLabel',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${expense.amount.toStringAsFixed(0)} $currencyCode',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      '${context.tr('Udział')}: ${otherShare.toStringAsFixed(0)} $currencyCode',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.warningColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                StatusChip(
                  label: context.tr(financeStatusDisplayLabel(expense.status)),
                  color: expense.status == ExpenseStatus.pending
                      ? BrandTokens.warn
                      : expense.status == ExpenseStatus.disputed
                          ? BrandTokens.action
                          : BrandTokens.olive,
                ),
                SizedBox(width: 8),
                Text(
                  '${context.tr('Zapłacił')}: $payerName · ${_splitLabel(expense.splitRatio)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    _showDetails ? Icons.expand_less : Icons.info_outline,
                    size: 18,
                    color: AppTheme.textHint,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: BrandTokens.tap,
                    minHeight: BrandTokens.tap,
                  ),
                  onPressed: () => setState(() => _showDetails = !_showDetails),
                ),
              ],
            ),
            if (expense.status == ExpenseStatus.settled) ...[
              SizedBox(height: 6),
              Text(
                context.tr('Uregulowane poza aplikacją'),
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (expense.note != null) ...[
              SizedBox(height: 8),
              Text(
                expense.note!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (_showDetails) ...[
              SizedBox(height: 8),
              Text(
                '${context.tr('Hash integralności')}: ${expense.hash}',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppTheme.textHint,
                  fontFamily: 'monospace',
                ),
              ),
            ],
            if (expense.hasReceipt) ...[
              SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _showReceipt(context, expense.id),
                  icon: const Icon(Icons.receipt, size: 16),
                  label: Text(
                    context.tr('Zobacz paragon'),
                    style: const TextStyle(fontSize: 12),
                  ),
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BrandTokens.nestedButtonBorderRadius(
                        outerRadius: 24,
                        padding: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            if (awaitingOther) ...[
              SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.warningColor.withValues(alpha: 0.08),
                  borderRadius: BrandTokens.buttonBorderRadius,
                  border: Border.all(
                    color: AppTheme.warningColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.hourglass_top,
                      size: 16,
                      color: AppTheme.warningColor,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${context.tr('Oczekuje na akceptację od')} $otherParentName',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (canRespond) ...[
              SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.close, size: 14),
                      label: Text(context.tr('Spór'),
                          style: TextStyle(fontSize: 12)),
                      onPressed: widget.onDispute,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.errorColor,
                        side: const BorderSide(color: AppTheme.errorColor),
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BrandTokens.nestedButtonBorderRadius(
                            outerRadius: 24,
                            padding: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check, size: 14),
                      label: Text(
                        context.tr('Akceptuj'),
                        style: TextStyle(fontSize: 12),
                      ),
                      onPressed: () => widget.onAccept(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.successColor,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BrandTokens.nestedButtonBorderRadius(
                            outerRadius: 24,
                            padding: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            // Backend FSM: only the payer may mark accepted → settled.
            if (!widget.isReadOnly &&
                userId != null &&
                expense.paidBy == userId &&
                expense.status == ExpenseStatus.accepted) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.check_circle_outline, size: 14),
                  label: const Text(
                    'Oznacz jako rozliczone',
                    style: TextStyle(fontSize: 12),
                  ),
                  onPressed: widget.onSettled,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textSecondary,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BrandTokens.nestedButtonBorderRadius(
                        outerRadius: 24,
                        padding: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
