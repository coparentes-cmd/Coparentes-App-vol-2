import 'package:flutter/material.dart';

import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';
import 'package:coparentes/l10n/app_strings.dart';

class DayActionButtons extends StatelessWidget {
  final VoidCallback onRequestSwap;

  const DayActionButtons({
    super.key,
    required this.onRequestSwap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr(
            'Zmiany w zatwierdzonym grafiku wymagają akceptacji drugiego rodzica.',
          ),
          style: BrandText.small.copyWith(color: BrandTokens.muted),
        ),
        const SizedBox(height: BrandTokens.space12),
        SizedBox(
          height: BrandTokens.tap,
          child: FilledButton(
            onPressed: onRequestSwap,
            style: FilledButton.styleFrom(
              backgroundColor: BrandTokens.action,
              foregroundColor: BrandTokens.creamLight,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(BrandTokens.radius)),
              ),
            ),
            child: Text(
              context.tr('Zmiana opieki'),
              style: BrandText.button.copyWith(color: BrandTokens.creamLight),
            ),
          ),
        ),
      ],
    );
  }
}
