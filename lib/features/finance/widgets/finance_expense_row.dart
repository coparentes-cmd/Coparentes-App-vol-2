import 'package:flutter/material.dart';

import '../../../models/models.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../finance_view_math.dart';
import 'finance_status_tag.dart';
import 'package:coparentes/l10n/app_strings.dart';

class FinanceExpenseRow extends StatelessWidget {
  final Expense expense;
  final String? viewerId;
  final String childLabel;
  final String payerLabel;
  final bool showBalanceEffect;
  final VoidCallback onTap;
  /// When set (with [onDispute]), shows inline Accept / dispute actions.
  final VoidCallback? onAccept;
  final VoidCallback? onDispute;
  /// Own pending: e.g. "Oczekuje na akceptację od Marek".
  final String? waitingLabel;

  const FinanceExpenseRow({
    super.key,
    required this.expense,
    required this.viewerId,
    required this.childLabel,
    required this.payerLabel,
    this.showBalanceEffect = false,
    required this.onTap,
    this.onAccept,
    this.onDispute,
    this.waitingLabel,
  });

  bool get _showActions => onAccept != null && onDispute != null;

  @override
  Widget build(BuildContext context) {
    final effect = viewerId == null
        ? null
        : rowBalanceEffect(expense: expense, viewerId: viewerId!);
    final semanticsBits = <String>[
      expense.title,
      financeStatusDisplayLabel(expense.status),
      formatZloty(expense.amount),
    ];
    if (effect != null) {
      if (!effect.countsTowardBalance &&
          expense.status == ExpenseStatus.pending) {
        semanticsBits.add(context.tr('po akceptacji'));
      } else if (expense.status == ExpenseStatus.disputed) {
        semanticsBits.add(context.tr('nie liczy się do salda'));
      } else if (expense.status == ExpenseStatus.settled) {
        semanticsBits.add(context.tr('rozliczone'));
      }
    }
    if (waitingLabel != null && waitingLabel!.trim().isNotEmpty) {
      semanticsBits.add(waitingLabel!);
    }

    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: BrandTokens.hair),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: BrandTokens.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            label: semanticsBits.join(', '),
            child: InkWell(
              onTap: onTap,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 4,
                      color: isDataOtherDot(categoryDotColor(expense.category))
                          ? BrandTokens.muted
                          : categoryDotColor(expense.category),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            expense.title,
                            style: BrandText.item.copyWith(color: BrandTokens.ink),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${expense.category} · $childLabel · $payerLabel',
                            style: BrandText.small
                                .copyWith(color: BrandTokens.muted),
                          ),
                          if (expense.status != ExpenseStatus.accepted) ...[
                            const SizedBox(height: 4),
                            FinanceStatusTag(status: expense.status),
                          ],
                          if (expense.status == ExpenseStatus.disputed &&
                              expense.note != null &&
                              expense.note!.trim().isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              expense.note!,
                              style: BrandText.small.copyWith(
                                color: BrandTokens.muted,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (showBalanceEffect && effect != null)
                      _EffectAmount(expense: expense, effect: effect)
                    else
                      Text(
                        formatZloty(expense.amount),
                        style: BrandText.item.copyWith(
                          color: BrandTokens.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (waitingLabel != null && waitingLabel!.trim().isNotEmpty) ...[
            const SizedBox(height: BrandTokens.space8),
            Text(
              waitingLabel!,
              style: BrandText.item.copyWith(
                color: BrandTokens.ink,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          if (_showActions) ...[
            const SizedBox(height: BrandTokens.space12),
            // Full-width stack avoids overflow of long PL secondary label on
            // narrow phones (Row+Expanded overflowed ~80px at 390 width).
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onAccept,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(44, 48),
                  backgroundColor: BrandTokens.action,
                  foregroundColor: BrandTokens.actionFg,
                  shape: const RoundedRectangleBorder(),
                ),
                child: Text(context.tr('Akceptuj')),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onDispute,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(44, 48),
                  foregroundColor: BrandTokens.ink,
                  side: const BorderSide(color: BrandTokens.ink),
                  shape: const RoundedRectangleBorder(),
                ),
                child: Text(context.tr('Oznacz jako sporny')),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EffectAmount extends StatelessWidget {
  final Expense expense;
  final ({double signedAmount, bool countsTowardBalance}) effect;

  const _EffectAmount({required this.expense, required this.effect});

  @override
  Widget build(BuildContext context) {
    final v = effect.signedAmount;
    final sign = v > 0 ? '+' : '−';
    final body = '$sign${formatZloty(v.abs())}';

    if (expense.status == ExpenseStatus.pending) {
      return _dimColumn(
        Text(
          body,
          style: BrandText.item.copyWith(color: BrandTokens.muted),
        ),
        context.tr('po akceptacji'),
      );
    }
    if (expense.status == ExpenseStatus.disputed) {
      return _dimColumn(
        Text(
          formatZloty(expense.amount),
          style: BrandText.item.copyWith(
            color: BrandTokens.muted,
            decoration: TextDecoration.lineThrough,
          ),
        ),
        context.tr('nie liczy się do salda'),
      );
    }
    if (expense.status == ExpenseStatus.settled) {
      return _dimColumn(
        Text(
          body,
          style: BrandText.item.copyWith(color: BrandTokens.muted),
        ),
        context.tr('rozliczone'),
      );
    }

    final color = v >= 0 ? BrandTokens.plus : BrandTokens.olive;
    return Text(
      body,
      style: BrandText.item.copyWith(color: color, fontWeight: FontWeight.w600),
    );
  }

  Widget _dimColumn(Widget top, String small) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        top,
        Text(
          small,
          style: BrandText.small.copyWith(color: BrandTokens.muted),
          textAlign: TextAlign.right,
        ),
      ],
    );
  }
}
