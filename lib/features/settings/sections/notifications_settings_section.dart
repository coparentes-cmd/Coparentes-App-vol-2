import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_strings.dart';
import '../../../providers/app_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/app_snackbar.dart';
import '../widgets/settings_checkbox_row.dart';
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
          SettingsCheckboxRow(
            label: context.tr('Nowe wiadomości'),
            hint: context.tr('Alert przy każdej nowej wiadomości'),
            value: ap.notifyMessages,
            onChanged: ap.setNotifyMessages,
          ),
          SettingsCheckboxRow(
            label: context.tr('Tryb wysokiego konfliktu'),
            hint: context.tr('HC – ograniczone powiadomienia'),
            value: ap.highConflictMode,
            showDivider: false,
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
