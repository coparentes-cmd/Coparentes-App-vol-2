import 'package:flutter/material.dart';

import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import 'package:coparentes/l10n/app_strings.dart';

/// Shared square header for child destination screens (Stage 7b).
class ChildDestinationHeader extends StatelessWidget {
  final Color background;
  final Color foreground;
  final String? eyebrow;
  final String title;
  final String? subtitle;
  final VoidCallback onBackToStart;
  final Widget? trailing;
  final Widget? belowTitle;

  const ChildDestinationHeader({
    super.key,
    required this.background,
    required this.foreground,
    this.eyebrow,
    required this.title,
    this.subtitle,
    required this.onBackToStart,
    this.trailing,
    this.belowTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: foreground,
                    minimumSize: const Size(BrandTokens.tap, BrandTokens.tap),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    alignment: Alignment.centerLeft,
                  ),
                  onPressed: onBackToStart,
                  child: Text(
                    context.tr('← Start'),
                    style: BrandTextChild.bodyStrong.copyWith(color: foreground),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (eyebrow != null && eyebrow!.isNotEmpty) ...[
                          Text(
                            eyebrow!,
                            style: BrandTextChild.eyebrow
                                .copyWith(color: foreground),
                          ),
                          const SizedBox(height: 6),
                        ],
                        Text(
                          title,
                          style: TextStyle(
                            fontFamily: BrandText.sans,
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            height: 1.05,
                            color: foreground,
                            fontVariations: const [
                              FontVariation('wght', 700),
                            ],
                          ),
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            subtitle!,
                            style: BrandTextChild.body.copyWith(color: foreground),
                          ),
                        ],
                        if (belowTitle != null) ...[
                          const SizedBox(height: 12),
                          belowTitle!,
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 12),
                    trailing!,
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
