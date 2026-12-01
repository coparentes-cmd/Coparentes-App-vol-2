import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/legal_config.dart';
import '../../../l10n/app_strings.dart';
import '../../../providers/app_provider.dart';
import '../../../theme/brand_tokens.dart';
import '../widgets/action_tile.dart';
import '../widgets/settings_divider.dart';
import 'settings_handlers.dart';
import 'settings_section_scaffold.dart';

class AppSettingsSection extends StatelessWidget {
  const AppSettingsSection({super.key});

  void _pickLanguageAndCountry(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.language, color: BrandTokens.action),
              title: Text(context.tr('Język')),
              onTap: () {
                Navigator.pop(sheetContext);
                pickLanguage(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.public, color: BrandTokens.action),
              title: Text(context.tr('Profil kraju')),
              onTap: () {
                Navigator.pop(sheetContext);
                pickCountryProfile(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ap = context.watch<AppProvider>();
    final languageLabel =
        ap.locale.languageCode == 'en' ? 'English' : 'Polski';

    return SettingsSectionScaffold(
      groupName: context.tr('Aplikacja'),
      body: ListView(
        children: [
          const SizedBox(height: BrandTokens.space8),
          ActionTile(
            icon: Icons.language_outlined,
            label: context.tr('Język i kraj'),
            subtitle:
                '$languageLabel · ${ap.countryProfile.name} · ${ap.currencyCode}',
            color: BrandTokens.action,
            isDark: false,
            onTap: () => _pickLanguageAndCountry(context),
          ),
          const SettingsDivider(),
          ActionTile(
            icon: Icons.support_agent_outlined,
            label: context.tr('Pomoc'),
            subtitle: LegalConfig.supportEmail,
            color: BrandTokens.action,
            isDark: false,
            onTap: () => openSupportMailto(
              subject: 'Pomoc — Coparentes',
              body: '',
            ),
          ),
        ],
      ),
    );
  }
}
