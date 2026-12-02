import 'package:flutter/material.dart';

import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';

class LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final IconData? icon;
  final bool dot;
  final Color? labelColor;
  final Color? markerBorder;
  final double fontSize;
  final double markerSize;

  const LegendItem({
    super.key,
    required this.color,
    required this.label,
    this.icon,
    this.dot = false,
    this.labelColor,
    this.markerBorder,
    this.fontSize = 13,
    this.markerSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    final marker = markerSize;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (dot)
          Container(
            width: marker * 0.5,
            height: marker * 0.5,
            decoration: BoxDecoration(
              color: color,
              border: markerBorder == null
                  ? null
                  : Border.all(color: markerBorder!, width: 1),
            ),
          )
        else if (icon != null)
          Icon(icon, size: marker * 0.875, color: color)
        else
          Container(
            width: marker,
            height: marker,
            decoration: BoxDecoration(
              color: color,
              border: markerBorder == null
                  ? null
                  : Border.all(color: markerBorder!, width: 1),
            ),
          ),
        const SizedBox(width: BrandTokens.space8),
        Text(
          label,
          style: BrandText.small.copyWith(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: labelColor ?? BrandTokens.muted,
          ),
        ),
      ],
    );
  }
}
