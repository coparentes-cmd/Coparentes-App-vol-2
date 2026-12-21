import 'package:flutter/material.dart';

import '../../../theme/brand_tokens.dart';
import '../../../widgets/brand_expand_add_button.dart';
import 'package:coparentes/l10n/app_strings.dart';

/// Pływający przycisk AI nad listą wiadomości, jak „+ Dodaj” na innych kartach.
class ChatAiAssistButton extends StatelessWidget {
  /// Odstęp od dolnej krawędzi listy — wyżej niż pole pisania.
  static const double bottomInset = BrandTokens.space24;
  static const double rightInset = BrandTokens.space16;

  final bool enabled;
  final VoidCallback onPressed;

  const ChatAiAssistButton({
    super.key,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return BrandExpandAddButton(
      key: const Key('message_compose_ai'),
      label: context.tr('AI'),
      icon: Icons.auto_awesome_outlined,
      color: BrandTokens.accent,
      pressEffect: true,
      minTapSize: BrandTokens.tap,
      onPressed: () {
        if (enabled) {
          onPressed();
        }
      },
    );
  }
}
