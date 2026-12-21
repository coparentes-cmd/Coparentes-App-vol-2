import 'package:flutter/material.dart';

import '../../../l10n/app_strings.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../widgets/brand_button.dart';

enum AiAssistSheetResult { use, ignore }

Future<AiAssistSheetResult?> showAiAssistSheet({
  required BuildContext context,
  required String original,
  required String suggestion,
}) {
  return showModalBottomSheet<AiAssistSheetResult>(
    context: context,
    backgroundColor: BrandTokens.bg,
    isScrollControlled: true,
    builder: (sheetContext) {
      final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.9;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              BrandTokens.gutter,
              BrandTokens.space16,
              BrandTokens.gutter,
              BrandTokens.space16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              Text(
                sheetContext.tr('Asystent AI'),
                style: BrandText.m.copyWith(
                  fontWeight: FontWeight.w600,
                  color: BrandTokens.ink,
                ),
              ),
              const SizedBox(height: BrandTokens.space12),
              Text(
                original,
                style: BrandText.s.copyWith(color: BrandTokens.muted),
              ),
              const SizedBox(height: BrandTokens.space12),
              Text(
                suggestion,
                style: BrandText.m.copyWith(color: BrandTokens.ink),
              ),
              const SizedBox(height: BrandTokens.space8),
              Text(
                sheetContext.tr('Sprawdź tekst przed wysłaniem.'),
                style: BrandText.s.copyWith(color: BrandTokens.muted),
              ),
              const SizedBox(height: BrandTokens.space16),
              BrandButton(
                key: const Key('ai_assist_use'),
                label: sheetContext.tr('Użyj'),
                onPressed: () =>
                    Navigator.pop(sheetContext, AiAssistSheetResult.use),
              ),
              const SizedBox(height: BrandTokens.space8),
              BrandButton(
                key: const Key('ai_assist_ignore'),
                label: sheetContext.tr('Ignoruj'),
                variant: BrandButtonVariant.secondary,
                onPressed: () =>
                    Navigator.pop(sheetContext, AiAssistSheetResult.ignore),
              ),
            ],
            ),
          ),
        ),
      );
    },
  );
}
