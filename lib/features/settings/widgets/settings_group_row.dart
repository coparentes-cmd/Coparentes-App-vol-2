import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';

/// Main Settings hub row (≥ 64 px): title, live summary, arrow.
class SettingsGroupRow extends StatelessWidget {
  final String title;
  final String summary;
  final VoidCallback onTap;
  final bool showDivider;

  const SettingsGroupRow({
    super.key,
    required this.title,
    required this.summary,
    required this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: BrandTokens.paper,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: BrandTokens.gutter,
                  vertical: BrandTokens.space12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            style: BrandText.m.copyWith(
                              fontWeight: FontWeight.w600,
                              color: BrandTokens.ink,
                            ),
                          ),
                          const SizedBox(height: BrandTokens.space4),
                          Text(
                            summary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: BrandText.s.copyWith(
                              color: BrandTokens.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: BrandTokens.space12),
                    Text(
                      '→',
                      style: BrandText.m.copyWith(
                        color: BrandTokens.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            thickness: 1,
            color: BrandTokens.rowHair,
          ),
      ],
    );
  }
}
