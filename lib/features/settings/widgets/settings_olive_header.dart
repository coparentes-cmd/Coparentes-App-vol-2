import 'package:flutter/material.dart';

import '../../../l10n/app_strings.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';

/// Peach (`BrandTokens.card`) header for Settings main and group screens.
/// Stage 6b exception: title uses Hanken 600 @ 30 px (not Newsreader hero).
class SettingsOliveHeader extends StatelessWidget {
  final String backLabel;
  final VoidCallback onBack;
  final String eyebrow;
  final String title;
  final String? subtitle;

  const SettingsOliveHeader({
    super.key,
    required this.backLabel,
    required this.onBack,
    required this.eyebrow,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: BrandTokens.card,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            BrandTokens.gutter,
            BrandTokens.space8,
            BrandTokens.gutter,
            BrandTokens.space24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: onBack,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 44,
                    minWidth: 44,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      backLabel,
                      style: BrandText.s.copyWith(
                        color: BrandTokens.ink,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: BrandTokens.space12),
              Text(
                eyebrow,
                style: BrandText.eyebrow.copyWith(
                  color: BrandTokens.muted,
                ),
              ),
              const SizedBox(height: BrandTokens.space8),
              Text(
                title,
                style: TextStyle(
                  fontFamily: BrandText.sans,
                  fontWeight: FontWeight.w600,
                  fontSize: 30,
                  height: 1.15,
                  color: BrandTokens.ink,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: BrandTokens.space8),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: BrandText.s.copyWith(
                    color: BrandTokens.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String settingsBackToSettingsLabel(BuildContext context) =>
    '← ${context.tr('Ustawienia')}';

String settingsBackLabel(BuildContext context) => '← ${context.tr('Wróć')}';
