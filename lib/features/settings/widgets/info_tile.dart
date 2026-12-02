import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';

class InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isDark;
  final Color? valueColor;

  const InfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: BrandTokens.gutter,
        vertical: BrandTokens.space12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: BrandTokens.muted, size: 20),
          const SizedBox(width: BrandTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: BrandText.s.copyWith(color: BrandTokens.muted),
                ),
                const SizedBox(height: BrandTokens.space4),
                Text(
                  value,
                  style: BrandText.m.copyWith(
                    fontWeight: FontWeight.w500,
                    color: valueColor ?? BrandTokens.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
