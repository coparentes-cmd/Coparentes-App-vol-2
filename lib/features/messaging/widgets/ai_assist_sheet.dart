import 'package:flutter/material.dart';

import '../../../l10n/app_strings.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../widgets/brand_button.dart';

enum AiAssistSheetResult { use, ignore }

const double _aiAssistButtonHeight = 32;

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
      final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.52;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              BrandTokens.gutter,
              BrandTokens.space12,
              BrandTokens.gutter,
              BrandTokens.space12,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  sheetContext.tr('Asystent AI'),
                  style: BrandText.s.copyWith(
                    fontWeight: FontWeight.w600,
                    color: BrandTokens.ink,
                  ),
                ),
                const SizedBox(height: BrandTokens.space8),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          original,
                          style: BrandText.s.copyWith(color: BrandTokens.muted),
                        ),
                        const SizedBox(height: BrandTokens.space8),
                        Text(
                          suggestion,
                          style: BrandText.m.copyWith(color: BrandTokens.ink),
                        ),
                        const SizedBox(height: BrandTokens.space8),
                        Text(
                          sheetContext.tr('Sprawdź tekst przed wysłaniem.'),
                          style: BrandText.s.copyWith(color: BrandTokens.muted),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: BrandTokens.space12),
                Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _AiAssistTapTarget(
                        onTap: () => Navigator.pop(
                          sheetContext,
                          AiAssistSheetResult.ignore,
                        ),
                        child: BrandButton(
                          key: const Key('ai_assist_ignore'),
                          label: sheetContext.tr('Ignoruj'),
                          variant: BrandButtonVariant.secondary,
                          height: _aiAssistButtonHeight,
                          horizontalPadding: 12,
                          onPressed: () => Navigator.pop(
                            sheetContext,
                            AiAssistSheetResult.ignore,
                          ),
                        ),
                      ),
                      const SizedBox(width: BrandTokens.space8),
                      _AiAssistTapTarget(
                        onTap: () => Navigator.pop(
                          sheetContext,
                          AiAssistSheetResult.use,
                        ),
                        child: BrandButton(
                          key: const Key('ai_assist_use'),
                          label: sheetContext.tr('Użyj'),
                          height: _aiAssistButtonHeight,
                          horizontalPadding: 14,
                          onPressed: () => Navigator.pop(
                            sheetContext,
                            AiAssistSheetResult.use,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _AiAssistTapTarget extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;

  const _AiAssistTapTarget({required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: BrandTokens.tap,
          minHeight: BrandTokens.tap,
        ),
        child: Center(child: child),
      ),
    );
  }
}
