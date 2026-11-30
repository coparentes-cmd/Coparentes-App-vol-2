import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';

/// Start menu row (book §8.3): title + meta + arrow — no numbers 01–04.
class DashboardNavRow extends StatelessWidget {
  /// Kept for call-site compatibility; not shown (Teal v7 / T3).
  final String number;
  final String title;
  final String meta;
  final Color accent;
  final bool metaEmphasized;
  final VoidCallback onTap;

  const DashboardNavRow({
    super.key,
    this.number = '',
    required this.title,
    required this.meta,
    this.accent = BrandTokens.brand,
    required this.onTap,
    this.metaEmphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    final showMeta = meta.trim().isNotEmpty;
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: BrandText.l.copyWith(color: BrandTokens.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (showMeta) ...[
                        const SizedBox(height: BrandTokens.space4),
                        Text(
                          meta,
                          style: BrandText.s.copyWith(
                            color: metaEmphasized
                                ? BrandTokens.warn
                                : BrandTokens.muted,
                            fontWeight: metaEmphasized
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: BrandTokens.space8),
                Text(
                  '→',
                  style: BrandText.l.copyWith(color: BrandTokens.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
