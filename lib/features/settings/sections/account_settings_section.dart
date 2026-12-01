import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_strings.dart';
import '../../../providers/app_provider.dart';
import '../../../theme/brand_tokens.dart';
import '../generate_recovery_code_flow.dart';
import '../widgets/action_tile.dart';
import '../widgets/info_tile.dart';
import '../widgets/settings_divider.dart';
import 'settings_handlers.dart';
import 'settings_section_scaffold.dart';

class AccountSettingsSection extends StatelessWidget {
  const AccountSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ap = context.watch<AppProvider>();
    final user = ap.currentUser;

    return SettingsSectionScaffold(
      groupName: context.tr('Konto'),
      body: ListView(
        children: [
          const SizedBox(height: BrandTokens.space8),
          InfoTile(
            icon: Icons.badge_outlined,
            label: context.tr('Imię i nazwisko'),
            value: user?.name ?? '—',
            isDark: false,
          ),
          const SettingsDivider(),
          InfoTile(
            icon: Icons.email_outlined,
            label: context.tr('E-mail'),
            value: user?.email ?? '—',
            isDark: false,
          ),
          const SettingsDivider(),
          InfoTile(
            icon: Icons.work_outline,
            label: context.tr('Rola'),
            value: capitalizeRoleLabel(ap.parentFamilyRoleLabel(user)),
            isDark: false,
          ),
          const SettingsDivider(),
          ActionTile(
            icon: Icons.edit_outlined,
            label: context.tr('Edytuj profil'),
            color: BrandTokens.action,
            isDark: false,
            onTap: () => showEditProfile(context, user),
          ),
          const SettingsDivider(),
          ActionTile(
            icon: Icons.password_outlined,
            label: context.tr('Zmień hasło'),
            color: BrandTokens.action,
            isDark: false,
            onTap: () => showChangePasswordSheet(context),
          ),
          const SettingsDivider(),
          ActionTile(
            key: const Key('settings_recovery_code'),
            icon: Icons.vpn_key_outlined,
            label: context.tr('Kod odzyskiwania'),
            subtitle: context.tr('Wygeneruj nowy kod E2E'),
            color: BrandTokens.action,
            isDark: false,
            onTap: () => runGenerateRecoveryCodeFlow(
              context,
              color: BrandTokens.action,
            ),
          ),
        ],
      ),
    );
  }
}
