import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../finance_view_math.dart';
import 'package:coparentes/l10n/app_strings.dart';

class CategoryBar extends StatelessWidget {
  final String category;
  final double amount;
  final double maxAmount;
  final String currencyCode;

  const CategoryBar({
    super.key,
    required this.category,
    required this.amount,
    required this.maxAmount,
    required this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = maxAmount > 0 ? amount / maxAmount : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.tr(category),
              style: BrandText.small.copyWith(color: BrandTokens.ink),
            ),
            Text(
              '${amount.toStringAsFixed(0)} $currencyCode',
              style: BrandText.bodyStrong.copyWith(color: BrandTokens.ink),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: ratio,
          backgroundColor: BrandTokens.parentASoft,
          color: isDataOtherDot(categoryDotColor(category))
              ? BrandTokens.muted
              : categoryDotColor(category),
          minHeight: 3,
        ),
      ],
    );
  }
}
