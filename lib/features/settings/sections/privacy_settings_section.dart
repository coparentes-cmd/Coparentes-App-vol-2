import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/legal_config.dart';
import '../../../l10n/app_strings.dart';
import '../../../screens/settings/privacy_consents_section.dart';
import '../../../services/cookie_consent/cookie_consent_controller.dart';
import '../../../theme/brand_tokens.dart';
import '../../../utils/open_url.dart';
import '../widgets/action_tile.dart';
import '../widgets/settings_divider.dart';
import 'settings_handlers.dart';
import 'settings_section_scaffold.dart';

class PrivacySettingsSection extends StatelessWidget {
  const PrivacySettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final privacyUrl = LegalConfig.privacyUrl.trim();
    final websiteUrl = LegalConfig.websiteUrl.trim();
    final showLegal = privacyUrl.isNotEmpty || websiteUrl.isNotEmpty;

    return SettingsSectionScaffold(
      groupName: context.tr('Prywatność'),
      body: ListView(
        children: [
          const SizedBox(height: BrandTokens.space8),
          const PrivacyConsentsSection(
            roleColor: BrandTokens.action,
            isDark: false,
          ),
          const SettingsDivider(),
          ActionTile(
            icon: Icons.cookie_outlined,
            label: context.tr('Cookies'),
            subtitle: context.tr('Ustawienia cookies'),
            color: BrandTokens.action,
            isDark: false,
            onTap: () =>
                context.read<CookieConsentController>().openSettings(),
          ),
          const SettingsDivider(),
          ActionTile(
            icon: Icons.download_outlined,
            label: context.tr('Pobierz moje dane (RODO)'),
            subtitle: context.tr('Wyślij wniosek e-mailem do supportu'),
            color: BrandTokens.action,
            isDark: false,
            onTap: () => showRodoExportDialog(context),
          ),
          if (showLegal) ...[
            const SettingsDivider(),
            ActionTile(
              icon: Icons.gavel_outlined,
              label: context.tr('Regulamin i polityka prywatności'),
              color: BrandTokens.action,
              isDark: false,
              onTap: () {
                final url =
                    privacyUrl.isNotEmpty ? privacyUrl : websiteUrl;
                openExternalUrl(url);
              },
            ),
          ],
          const SizedBox(height: BrandTokens.space32),
        ],
      ),
    );
  }
}
