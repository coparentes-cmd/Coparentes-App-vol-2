import 'package:flutter/material.dart';

import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';
import 'package:coparentes/l10n/app_strings.dart';

class ScheduleSetupBanner extends StatelessWidget {
  final VoidCallback onPressed;

  const ScheduleSetupBanner({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        BrandTokens.gutter,
        BrandTokens.space8,
        BrandTokens.gutter,
        0,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: BrandTokens.parentASoft,
          border: Border.all(color: BrandTokens.lineColor),
        ),
        child: Padding(
          padding: const EdgeInsets.all(BrandTokens.space12),
          child: Row(
            children: [
              const Icon(Icons.view_week, color: BrandTokens.parentA),
              const SizedBox(width: BrandTokens.space12),
              Expanded(
                child: Text(
                  context.tr(
                    'Ustawcie wspólny grafik opieki — drugi rodzic musi go zaakceptować.',
                  ),
                  style: BrandText.small.copyWith(color: BrandTokens.ink),
                ),
              ),
              TextButton(
                onPressed: onPressed,
                style: TextButton.styleFrom(
                  foregroundColor: BrandTokens.action,
                  minimumSize: const Size(BrandTokens.tap, BrandTokens.tap),
                ),
                child: Text(
                  context.tr('Utwórz grafik'),
                  style: BrandText.button.copyWith(color: BrandTokens.action),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
