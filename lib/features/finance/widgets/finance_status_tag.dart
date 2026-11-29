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

  static (Color, Color, Border?) _colors(ExpenseStatus status) {
    switch (status) {
      case ExpenseStatus.pending:
        return (BrandTokens.solaceSoft, BrandTokens.warn, null);
      case ExpenseStatus.accepted:
        return (BrandTokens.parentBSoft, BrandTokens.olive, null);
      case ExpenseStatus.disputed:
        return (BrandTokens.rejectSoft, BrandTokens.action, null);
      case ExpenseStatus.settled:
        return (
          Colors.transparent,
          BrandTokens.muted,
          Border.all(color: BrandTokens.hair),
        );
    }
  }
}
