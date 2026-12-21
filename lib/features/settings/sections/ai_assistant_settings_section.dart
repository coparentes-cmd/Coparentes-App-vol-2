import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_strings.dart';
import '../../../providers/app_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/brand_tokens.dart';
import '../../../utils/app_snackbar.dart';
import '../../../widgets/brand_button.dart';
import '../widgets/switch_tile.dart';
import 'settings_section_scaffold.dart';

const aiAssistantConsentText =
    'Włączając Asystenta AI, zgadzasz się, aby treść wiadomości, którą wskażesz przyciskiem AI, została przekazana firmie Anthropic (dostawcy modelu Claude) wyłącznie w celu zaproponowania nowej wersji tej wiadomości. Nic nie jest wysyłane do drugiego rodzica bez Twojego „Wyślij”. Zgodę wycofasz w każdej chwili, wyłączając przełącznik.';

class AiAssistantSettingsSection extends StatelessWidget {
  const AiAssistantSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ap = context.watch<AppProvider>();

    return SettingsSectionScaffold(
      groupName: context.tr('Asystent AI'),
      body: ListView(
        children: [
          const SizedBox(height: BrandTokens.space8),
          SwitchTile(
            key: const Key('ai_assistant_switch'),
            icon: Icons.auto_awesome_outlined,
            label: context.tr('Asystent AI'),
            subtitle: context.tr(
              'Propozycja treści tylko po naciśnięciu przycisku AI',
            ),
            value: ap.aiAssistantEnabled,
            activeColor: BrandTokens.action,
            isDark: false,
            onChanged: ap.aiAssistantSettingsVisible
                ? (next) => _onToggle(context, ap, next)
                : null,
          ),
        ],
      ),
    );
  }

  Future<void> _onToggle(
    BuildContext context,
    AppProvider ap,
    bool next,
  ) async {
    if (!next) {
      final ok = await ap.setAiAssistantEnabled(false);
      if (!context.mounted) {
        return;
      }
      if (!ok) {
        ScaffoldMessenger.of(context).showTopSnackBar(
          SnackBar(
            content: Text(
              ap.authError ?? context.tr('Nie udało się wyłączyć Asystenta AI.'),
            ),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
      return;
    }

    final agreed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: BrandTokens.bg,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(dialogContext.tr(aiAssistantConsentText)),
              const SizedBox(height: BrandTokens.space16),
              BrandButton(
                key: const Key('ai_consent_agree'),
                label: dialogContext.tr('Zgadzam się'),
                onPressed: () => Navigator.pop(dialogContext, true),
              ),
              const SizedBox(height: BrandTokens.space8),
              BrandButton(
                key: const Key('ai_consent_cancel'),
                label: dialogContext.tr('Anuluj'),
                variant: BrandButtonVariant.secondary,
                onPressed: () => Navigator.pop(dialogContext, false),
              ),
            ],
          ),
        );
      },
    );

    if (agreed != true) {
      return;
    }
    final ok = await ap.setAiAssistantEnabled(true);
    if (!context.mounted) {
      return;
    }
    if (!ok) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            ap.authError ?? context.tr('Nie udało się włączyć Asystenta AI.'),
          ),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }
}
