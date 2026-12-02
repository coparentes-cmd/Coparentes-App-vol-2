import 'package:flutter/material.dart';

import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BrandTokens.paper,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: BrandTokens.tap),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: BrandTokens.space12,
              horizontal: BrandTokens.space12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(height: BrandTokens.space8),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: BrandText.bodyStrong.copyWith(
                    color: color,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: BrandTokens.space4),
                Text(
                  label,
                  style: BrandText.tag.copyWith(color: BrandTokens.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
