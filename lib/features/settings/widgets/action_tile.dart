import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';

class ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final Color color;
  final bool isDark;
  final VoidCallback? onTap;

  const ActionTile({
    super.key,
    required this.icon,
    required this.label,
    this.subtitle,
    required this.color,
    required this.isDark,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = onTap == null ? BrandTokens.muted : BrandTokens.ink;
    return Material(
      color: BrandTokens.paper,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BrandTokens.gutter,
              vertical: BrandTokens.space12,
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: BrandTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: BrandText.m.copyWith(
                          fontWeight: FontWeight.w500,
                          color: titleColor,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: BrandTokens.space4),
                        Text(
                          subtitle!,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: BrandText.s.copyWith(color: BrandTokens.muted),
                        ),
                      ],
                    ],
                  ),
                ),
                if (onTap != null)
                  Text(
                    '→',
                    style: BrandText.m.copyWith(color: BrandTokens.muted),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
