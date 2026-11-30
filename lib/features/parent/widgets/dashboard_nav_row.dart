import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';

/// Numbered Start menu row (01–04) per brand guidelines §8.3.
class DashboardNavRow extends StatelessWidget {
  final String number;
  final String title;
  final String meta;
  final Color accent;
  final bool metaEmphasized;
  final VoidCallback onTap;

  const DashboardNavRow({
    super.key,
    required this.number,
    required this.title,
    required this.meta,
    required this.accent,
    required this.onTap,
    this.metaEmphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: BrandTokens.tap),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BrandTokens.gutter,
              vertical: BrandTokens.space12,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 3,
                  height: 36,
                  color: accent,
                ),
                const SizedBox(width: BrandTokens.space12),
                SizedBox(
                  width: 28,
                  child: Text(
                    number,
                    style: BrandText.tag.copyWith(color: BrandTokens.muted),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: BrandText.navItem.copyWith(
                          color: BrandTokens.olive,
                          fontSize: 22,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: BrandTokens.space4),
                      Text(
                        meta,
                        style: BrandText.small.copyWith(
                          color: metaEmphasized
                              ? BrandTokens.action
                              : BrandTokens.muted,
                          fontWeight:
                              metaEmphasized ? FontWeight.w600 : FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: BrandTokens.space8),
                Text(
                  '→',
                  style: BrandText.bodyStrong.copyWith(color: BrandTokens.olive),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
