import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/api/app_api_client.dart';
import '../../../models/models.dart';
import '../../../providers/app_provider.dart';
import '../../../providers/finance_provider.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../finance_view_math.dart';
import 'finance_status_tag.dart';
import 'package:coparentes/l10n/app_strings.dart';

class ExpenseDetailView extends StatelessWidget {
  final Expense expense;
  final bool isReadOnly;
  final String? currentUserId;
  final List<AppUser> members;
  final List<ChildProfile> children;
  final VoidCallback onBack;
  final VoidCallback onDispute;
  final Future<void> Function() onAccept;
  final Future<void> Function() onSettled;

  const ExpenseDetailView({
    super.key,
    required this.expense,
    required this.isReadOnly,
    required this.currentUserId,
    required this.members,
    required this.children,
    required this.onBack,
    required this.onDispute,
    required this.onAccept,
    required this.onSettled,
  });

  String _memberName(String userId) {
    for (final m in members) {
      if (m.id == userId) return m.name.split(' ').first;
    }
    return 'Rodzic';
  }

  String _childrenLabel() {
    if (expense.childIds.isEmpty) return 'Wszystkie';
    final names = expense.childIds.map((id) {
      for (final c in children) {
        if (c.id == id) return c.name.split(' ').first;
      }
      return null;
    }).whereType<String>();
    final list = names.toList();
    if (list.isEmpty) return 'Wszystkie';
    return list.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final userId = currentUserId;
    final canRespond =
        userId != null && finance.canRespondToExpense(expense, userId);
    final awaiting =
        userId != null && finance.isAwaitingOtherParent(expense, userId);
    final canSettle = !isReadOnly &&
        userId != null &&
        expense.paidBy == userId &&
        expense.status == ExpenseStatus.accepted;
    final mine = userId != null && expense.paidBy == userId;
    final payerName = _memberName(expense.paidBy);
    final otherShare = expense.amountDue;
    final myShare = expense.amount - otherShare;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        BrandTokens.gutter,
        BrandTokens.space8,
        BrandTokens.gutter,
        BrandTokens.space48,
      ),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, size: 18, color: BrandTokens.ink),
            label: Text(
              context.tr('Wróć'),
              style: BrandText.bodyStrong.copyWith(color: BrandTokens.ink),
            ),
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              foregroundColor: BrandTokens.ink,
              shape: RoundedRectangleBorder(
                borderRadius: BrandTokens.buttonBorderRadius,
              ),
            ),
          ),
        ),
        Text(
          '${expense.category} · ${_childrenLabel()} · ${shortDatePl(expense.date)}',
          style: BrandText.eyebrow.copyWith(color: BrandTokens.gold),
        ),
        const SizedBox(height: BrandTokens.space8),
        Text(
          expense.title,
          style: BrandText.h1.copyWith(
            color: BrandTokens.ink,
            fontSize: 28,
            height: 1.15,
          ),
        ),
        const SizedBox(height: BrandTokens.space12),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: formatZloty(expense.amount, withCurrency: false),
                  style: BrandText.displayXl.copyWith(
                    color: BrandTokens.ink,
                    fontSize: 56,
                  ),
                ),
                TextSpan(
                  text: ' zł',
                  style: BrandText.amountL.copyWith(
                    color: BrandTokens.gold,
                    fontStyle: FontStyle.italic,
                    fontSize: 28,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: BrandTokens.space8),
        FinanceStatusTag(status: expense.status),
        if (expense.note != null && expense.note!.trim().isNotEmpty) ...[
          const SizedBox(height: BrandTokens.space12),
          Text(
            '${context.tr('Komentarz')}: ${expense.note}',
            style: BrandText.body.copyWith(color: BrandTokens.muted),
          ),
        ],
        const SizedBox(height: BrandTokens.space24),
        const Divider(height: 1, color: BrandTokens.olive),
        const SizedBox(height: BrandTokens.space16),
        Text(
          context.tr('Zapłacił(a)').toUpperCase(),
          style: BrandText.eyebrow.copyWith(color: BrandTokens.gold),
        ),
        const SizedBox(height: 4),
        Text(
          mine ? '$payerName (${context.tr('Ty')})' : payerName,
          style: BrandText.bodyStrong.copyWith(color: BrandTokens.ink),
        ),
        const SizedBox(height: BrandTokens.space16),
        Text(
          context.tr('Podział').toUpperCase(),
          style: BrandText.eyebrow.copyWith(color: BrandTokens.gold),
        ),
        const SizedBox(height: 4),
        Text(
          '${(expense.splitRatio * 100).round()}/${(100 - expense.splitRatio * 100).round()}',
          style: BrandText.body.copyWith(color: BrandTokens.ink),
        ),
        const SizedBox(height: BrandTokens.space8),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('Twoja część'),
                    style: BrandText.small.copyWith(color: BrandTokens.muted),
                  ),
                  Text(
                    formatZloty(mine ? expense.amount - otherShare : otherShare),
                    style: BrandText.h2.copyWith(
                      color: BrandTokens.ink,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('Część drugiego rodzica'),
                    style: BrandText.small.copyWith(color: BrandTokens.muted),
                  ),
                  Text(
                    formatZloty(mine ? otherShare : myShare),
                    style: BrandText.h2.copyWith(
                      color: BrandTokens.ink,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (awaiting) ...[
          const SizedBox(height: BrandTokens.space24),
          Text(
            '${context.tr('Oczekuje na akceptację od')} ${_memberName(_otherParentId(userId) ?? '')}',
            style: BrandText.item.copyWith(
              color: BrandTokens.ink,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
        if (canRespond) ...[
          const SizedBox(height: BrandTokens.space24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onDispute,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(44, 48),
                    foregroundColor: BrandTokens.ink,
                    side: const BorderSide(color: BrandTokens.ink),
                    shape: RoundedRectangleBorder(
                      borderRadius: BrandTokens.buttonBorderRadius,
                    ),
                  ),
                  child: Text(context.tr('Oznacz jako sporny')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => onAccept(),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(44, 48),
                    backgroundColor: BrandTokens.action,
                    foregroundColor: BrandTokens.actionFg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BrandTokens.buttonBorderRadius,
                    ),
                  ),
                  child: Text(context.tr('Akceptuj')),
                ),
              ),
            ],
          ),
        ],
        if (canSettle) ...[
          const SizedBox(height: BrandTokens.space16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => onSettled(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(44, 48),
                foregroundColor: BrandTokens.ink,
                side: const BorderSide(color: BrandTokens.ink),
                shape: RoundedRectangleBorder(
                  borderRadius: BrandTokens.buttonBorderRadius,
                ),
              ),
              child: Text(context.tr('Oznacz jako rozliczone')),
            ),
          ),
        ],
      ],
    );
  }

  String? _otherParentId(String userId) {
    for (final m in members) {
      if ((m.role == UserRole.parentA || m.role == UserRole.parentB) &&
          m.id != userId) {
        return m.id;
      }
    }
    return null;
  }
}

/// Shared snack helper for status errors (detail + screen).
String financeStatusErrorMessage(Object error, {required String fallback}) {
  if (error is ApiException &&
      error.statusCode == 403 &&
      error.message == 'forbidden_status_transition') {
    return 'Ta zmiana statusu wydatku nie jest dozwolona.';
  }
  return fallback;
}
