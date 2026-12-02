import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_strings.dart';
import '../../../providers/app_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/brand_tokens.dart';
import '../../../utils/app_snackbar.dart';
import '../widgets/settings_divider.dart';
import '../widgets/switch_tile.dart';
import 'settings_section_scaffold.dart';

class NotificationsSettingsSection extends StatelessWidget {
  const NotificationsSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ap = context.watch<AppProvider>();

    return SettingsSectionScaffold(
      groupName: context.tr('Powiadomienia'),
      body: ListView(
        children: [
          const SizedBox(height: BrandTokens.space8),
          SwitchTile(
            icon: Icons.chat_bubble_outline,
            label: context.tr('Nowe wiadomości'),
            subtitle: context.tr('Alert przy każdej nowej wiadomości'),
            value: ap.notifyMessages,
            activeColor: BrandTokens.olive,
            isDark: false,
            onChanged: ap.setNotifyMessages,
          ),
          const SettingsDivider(),
          SwitchTile(
            icon: Icons.warning_amber_outlined,
            label: context.tr('Tryb wysokiego konfliktu'),
            subtitle: context.tr('HC – ograniczone powiadomienia'),
            value: ap.highConflictMode,
            activeColor: BrandTokens.olive,
            isDark: false,
            onChanged: ap.isDemoMode
                ? (_) => ap.toggleHighConflictMode()
                : (_) async {
                    await ap.toggleHighConflictMode();
                    if (!context.mounted) return;
                    if (ap.authError != null) {
                      ScaffoldMessenger.of(context).showTopSnackBar(
                        SnackBar(
                          content: Text(
                            ap.authError ??
                                context.tr(
                                  'Nie udało się zaktualizować trybu konfliktu.',
                                ),
                          ),
                          backgroundColor: AppTheme.errorColor,
                        ),
                      );
                    }
                  },
          ),
        ],
      ),
    );
  }
}
