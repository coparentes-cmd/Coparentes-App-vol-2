import 'package:flutter/material.dart';

import '../../../models/models.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../widgets/brand_button.dart';
import '../finance_view_math.dart';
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

  /// Linia marki nad wierszem zamiast pod nim (sekcja „Do decyzji”, żeby
  /// nie dublować linii z kolejną sekcją).
  final bool lineOnTop;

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
    this.lineOnTop = false,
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

    // lineOnTop kept for call-site compatibility (was brand hairline).
    final _ = lineOnTop;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: semanticsBits.join(', '),
          child: BrandListRowSurface(
            margin: const EdgeInsets.symmetric(vertical: 3),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: BrandTokens.space12,
                vertical: BrandTokens.space12,
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            expense.title,
                            style:
                                BrandText.item.copyWith(color: BrandTokens.ink),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${expense.category} · $childLabel · $payerLabel',
                            style: BrandText.small
                                .copyWith(color: BrandTokens.muted),
                          ),
                          if (expense.status != ExpenseStatus.accepted) ...[
                            const SizedBox(height: 6),
                            _StatusMeta(status: expense.status),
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
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          fontVariations: const [FontVariation('wght', 600)],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (waitingLabel != null && waitingLabel!.trim().isNotEmpty) ...[
          const SizedBox(height: BrandTokens.space8),
          Text(
            waitingLabel!,
            style: BrandText.small.copyWith(
              color: BrandTokens.muted,
              fontSize: 14,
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
                shape: RoundedRectangleBorder(
                  borderRadius: BrandTokens.buttonBorderRadius,
                ),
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
                shape: RoundedRectangleBorder(
                  borderRadius: BrandTokens.buttonBorderRadius,
                ),
              ),
              child: Text(context.tr('Oznacz jako sporny')),
            ),
          ),
        ],
      ],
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

/// Status jak wyróżniona meta na Start: kwadrat 8×8 + etykieta Hanken 12 w700.
class _StatusMeta extends StatelessWidget {
  final ExpenseStatus status;

  const _StatusMeta({required this.status});

  @override
  Widget build(BuildContext context) {
    final label = context.tr(financeStatusDisplayLabel(status));
    // Oddane = spokojny stan (szary kwadrat); reszta wymaga uwagi (koral).
    final square = status == ExpenseStatus.settled
        ? BrandTokens.muted
        : BrandTokens.accent;
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 8,
              height: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: square,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: BrandText.small.copyWith(
                  color: BrandTokens.ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation('wght', 700)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
