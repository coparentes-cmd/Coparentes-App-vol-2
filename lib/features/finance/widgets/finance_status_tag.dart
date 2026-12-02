import 'package:flutter/material.dart';

import '../../../models/models.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../finance_view_math.dart';
import 'package:coparentes/l10n/app_strings.dart';

class FinanceStatusTag extends StatelessWidget {
  final ExpenseStatus status;

  const FinanceStatusTag({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final label = context.tr(financeStatusDisplayLabel(status));
    final (bg, fg, border) = _colors(status);
    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: bg,
          border: border,
        ),
        child: Text(
          label.toUpperCase(),
          style: BrandText.tag.copyWith(color: fg),
        ),
      ),
    );
  }

  /// Book §8.4 + GO T5: Sporny (disputed) = pending chrome (warn), not error.
  static (Color, Color, Border?) _colors(ExpenseStatus status) {
    switch (status) {
      case ExpenseStatus.pending:
      case ExpenseStatus.disputed:
        return (
          BrandTokens.bg,
          BrandTokens.warn,
          Border.all(color: BrandTokens.warn, width: 1),
        );
      case ExpenseStatus.accepted:
        return (BrandTokens.card, BrandTokens.brand, null);
      case ExpenseStatus.settled:
        return (
          Colors.transparent,
          BrandTokens.muted,
          Border.all(color: BrandTokens.lineColor, width: 1),
        );
    }
  }
}
