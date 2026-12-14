import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';

class PeriodChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const PeriodChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label, style: BrandText.small),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: BrandTokens.action.withValues(alpha: 0.15),
      checkmarkColor: BrandTokens.action,
      side: const BorderSide(color: BrandTokens.olive),
      shape: RoundedRectangleBorder(
        borderRadius: BrandTokens.buttonBorderRadius,
      ),
    );
  }
}
