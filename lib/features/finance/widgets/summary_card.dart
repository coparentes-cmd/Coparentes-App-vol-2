import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';

class SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final Color color;
  final IconData icon;
  final String currencyCode;
  final VoidCallback? onTap;

  const SummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.color,
    required this.icon,
    required this.currencyCode,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: BrandTokens.space8),
        Text(
          '${amount.toStringAsFixed(0)} $currencyCode',
          style: BrandText.item.copyWith(color: color),
        ),
        Text(
          title,
          style: BrandText.small.copyWith(color: BrandTokens.muted),
        ),
      ],
    );

    return Material(
      color: BrandTokens.paper,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(BrandTokens.space16),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: BrandTokens.hair)),
          ),
          child: content,
        ),
      ),
    );
  }
}
