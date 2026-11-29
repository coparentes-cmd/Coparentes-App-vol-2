import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';

class StatusCountChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final VoidCallback? onTap;

  const StatusCountChip({
    super.key,
    required this.label,
    required this.count,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BrandTokens.paper,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: BrandTokens.hair)),
          ),
          child: Column(
            children: [
              Text(
                '$count',
                style: BrandText.item.copyWith(color: color),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: BrandText.small.copyWith(color: BrandTokens.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
