import 'package:flutter/material.dart';

import '../../../models/models.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../widgets/common_widgets.dart';
import 'package:coparentes/l10n/app_strings.dart';

class SwapMessageActions extends StatelessWidget {
  final SwapRequest swap;
  final bool alignEnd;
  final bool isLoading;
  final bool autofocus;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final BorderRadius borderRadius;

  const SwapMessageActions({
    super.key,
    required this.swap,
    required this.alignEnd,
    required this.isLoading,
    this.autofocus = false,
    required this.onAccept,
    required this.onReject,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(BrandTokens.radiusButton),
    ),
  });

  @override
  Widget build(BuildContext context) {
    return EnterAcceptScope(
      onAccept: onAccept,
      enabled: !isLoading,
      autofocus: autofocus,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 46,
            width: double.infinity,
            child: FilledButton(
              onPressed: isLoading ? null : onAccept,
              style: FilledButton.styleFrom(
                backgroundColor: BrandTokens.action,
                foregroundColor: BrandTokens.actionFg,
                shape: RoundedRectangleBorder(
                  borderRadius: borderRadius,
                ),
                textStyle: BrandText.s.copyWith(fontWeight: FontWeight.w600),
              ),
              child: isLoading
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: BrandTokens.actionFg,
                      ),
                    )
                  : Text(context.tr('Akceptuj')),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 46,
            width: double.infinity,
            child: OutlinedButton(
              onPressed: isLoading ? null : onReject,
              style: OutlinedButton.styleFrom(
                foregroundColor: BrandTokens.olive,
                side: const BorderSide(color: BrandTokens.olive),
                shape: RoundedRectangleBorder(
                  borderRadius: borderRadius,
                ),
                textStyle: BrandText.s.copyWith(fontWeight: FontWeight.w600),
              ),
              child: Text(context.tr('Odrzuć')),
            ),
          ),
        ],
      ),
    );
  }
}
