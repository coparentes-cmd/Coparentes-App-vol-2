import 'package:flutter/material.dart';

import 'package:coparentes/l10n/app_strings.dart';

import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../finance_view_math.dart';

/// Presentation-only split picker for [AddExpenseSheet] (Stage 5b).
///
/// Preset ratios match the pre-existing chip list; [splitRatio] is still
/// „udział drugiego rodzica” (see sheet label). Live preview uses
/// [Expense.amountDue] math: other = amount × ratio, mine = amount − other.
class ExpenseSplitSelector extends StatelessWidget {
  final double splitRatio;
  final ValueChanged<double> onChanged;
  final double? amount;
  final String otherParentFirstName;
  final List<({String label, double ratio})> presets;

  const ExpenseSplitSelector({
    super.key,
    required this.splitRatio,
    required this.onChanged,
    required this.amount,
    required this.otherParentFirstName,
    required this.presets,
  });

  @override
  Widget build(BuildContext context) {
    final otherName = otherParentFirstName.trim().isEmpty
        ? context.tr('drugi rodzic')
        : otherParentFirstName.trim();
    final safeAmount = (amount == null || amount!.isNaN || amount! < 0)
        ? 0.0
        : amount!;
    final otherShare = roundToGrosze(safeAmount * splitRatio);
    final myShare = roundToGrosze(safeAmount - otherShare);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('Podział kosztów (udział drugiego rodzica)'),
          style: BrandText.small.copyWith(color: BrandTokens.muted),
        ),
        const SizedBox(height: BrandTokens.space8),
        Semantics(
          label: context.tr('Podział kosztów (udział drugiego rodzica)'),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: BrandTokens.tap),
            padding: const EdgeInsets.symmetric(horizontal: BrandTokens.space8),
            decoration: BoxDecoration(
              border: Border.all(color: BrandTokens.olive),
              color: BrandTokens.paper,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<double>(
                value: splitRatio,
                isExpanded: true,
                iconEnabledColor: BrandTokens.ink,
                dropdownColor: BrandTokens.paper,
                style: BrandText.body.copyWith(color: BrandTokens.ink),
                items: [
                  for (final preset in presets)
                    DropdownMenuItem<double>(
                      value: preset.ratio,
                      child: Text(
                        preset.label,
                        style: BrandText.body.copyWith(color: BrandTokens.ink),
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) onChanged(value);
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: BrandTokens.space12),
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
                  const SizedBox(height: BrandTokens.space4),
                  Text(
                    formatZloty(myShare),
                    style: BrandText.item.copyWith(
                      color: BrandTokens.ink,
                      fontSize: 18,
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
                    '${context.tr('część')} $otherName',
                    style: BrandText.small.copyWith(color: BrandTokens.muted),
                  ),
                  const SizedBox(height: BrandTokens.space4),
                  Text(
                    formatZloty(otherShare),
                    style: BrandText.item.copyWith(
                      color: BrandTokens.ink,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
