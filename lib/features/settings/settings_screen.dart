import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_strings.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../theme/brand_text.dart';
import '../../theme/brand_tokens.dart';
import 'sections/account_settings_section.dart';
import 'sections/ai_assistant_settings_section.dart';
import 'sections/app_settings_section.dart';
import 'sections/family_settings_section.dart';
import 'sections/notifications_settings_section.dart';
import 'sections/privacy_settings_section.dart';
import 'sections/reports_settings_section.dart';
import 'sections/settings_handlers.dart';
import 'sections/settings_focus.dart';
import 'widgets/settings_group_row.dart';
import 'widgets/settings_olive_header.dart';

export 'sections/settings_focus.dart';

class SettingsScreen extends StatefulWidget {
  final SettingsFocus? focus;

  const SettingsScreen({super.key, this.focus});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _versionLabel = '';
  bool _didApplyFocus = false;

  @override
  void initState() {
    super.initState();
    _loadVersion();
    if (widget.focus != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _didApplyFocus) return;
        _didApplyFocus = true;
        _openFamily(focus: widget.focus);
      });
    }
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform().timeout(
        const Duration(seconds: 2),
      );
      if (!mounted) return;
      setState(() {
        _versionLabel = '${info.version} (${info.buildNumber})';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _versionLabel = '1.0.0');
    }
  }

  Future<void> _openFamily({SettingsFocus? focus}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FamilySettingsSection(focus: focus),
      ),
    );
  }

  Future<void> _open(Widget page) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  String _familySummary(AppProvider ap) {
    final workspace = ap.currentWorkspace;
    final user = ap.currentUser;
    final others = (workspace?.members ?? const <AppUser>[])
        .where((m) =>
            m.id != user?.id &&
            (m.role == UserRole.parentA || m.role == UserRole.parentB))
        .map((m) => m.name)
        .toList();
    final children =
        (workspace?.children ?? const []).map((c) => c.name).toList();
    final names = [...others, ...children];
    final people =
        names.isEmpty ? context.tr('Brak członków') : names.join(', ');
    final space = workspace?.name ?? '—';
    return '$people · $space';
  }

  String _notificationsSummary(AppProvider ap) {
    final messages = ap.notifyMessages
        ? context.tr('Wiadomości włączone')
        : context.tr('Wiadomości wyłączone');
    final conflict = ap.highConflictMode
        ? context.tr('tryb konfliktu włączony')
        : context.tr('tryb konfliktu wyłączony');
    return '$messages · $conflict';
  }

  @override
  Widget build(BuildContext context) {
    final ap = context.watch<AppProvider>();
    final user = ap.currentUser;
    final role = capitalizeRoleLabel(ap.parentFamilyRoleLabel(user));
    final subtitle =
        '${user?.name ?? '—'} · $role · ${user?.email ?? ''}';

    return PopScope(
      canPop: true,
      child: Scaffold(
      backgroundColor: BrandTokens.paper,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsOliveHeader(
            backLabel: settingsBackLabel(context),
            onBack: () {
              final nav = Navigator.of(context);
              if (nav.canPop()) {
                nav.pop();
              }
            },
            eyebrow: context.tr('USTAWIENIA'),
            title: context.tr('Ustawienia'),
            subtitle: subtitle,
          ),
          Expanded(
            child: ListView(
              children: [
                SettingsGroupRow(
                  key: const Key('settings_group_family'),
                  title: context.tr('Rodzina'),
                  summary: _familySummary(ap),
                  onTap: () => _openFamily(),
                ),
                if (user?.role == UserRole.parentA ||
                    user?.role == UserRole.parentB)
                  SettingsGroupRow(
                    key: const Key('settings_group_reports'),
                    title: context.tr('Raporty'),
                    summary: context.tr(
                      'Kalendarz, finanse, czat, dokumenty w jednym PDF',
                    ),
                    onTap: () => _open(const ReportsSettingsSection()),
                  ),
                SettingsGroupRow(
                  key: const Key('settings_group_notifications'),
                  title: context.tr('Powiadomienia'),
                  summary: _notificationsSummary(ap),
                  onTap: () => _open(const NotificationsSettingsSection()),
                ),
                SettingsGroupRow(
                  key: const Key('settings_group_account'),
                  title: context.tr('Konto'),
                  summary: context.tr('Imię, e-mail, hasło'),
                  onTap: () => _open(const AccountSettingsSection()),
                ),
                SettingsGroupRow(
                  key: const Key('settings_group_privacy'),
                  title: context.tr('Prywatność'),
                  summary: context.tr('Zgody, Twoje dane, regulamin'),
                  onTap: () => _open(const PrivacySettingsSection()),
                ),
                if (ap.aiAssistantSettingsVisible)
                  SettingsGroupRow(
                    key: const Key('settings_group_ai'),
                    title: context.tr('Asystent AI'),
                    summary: ap.aiAssistantEnabled
                        ? context.tr('Włączony')
                        : context.tr('Wyłączony'),
                    onTap: () => _open(const AiAssistantSettingsSection()),
                  ),
                SettingsGroupRow(
                  key: const Key('settings_group_app'),
                  title: context.tr('Aplikacja'),
                  summary: context.tr('Język i kraj · pomoc'),
                  onTap: () => _open(const AppSettingsSection()),
                  showDivider: false,
                ),
                const SizedBox(height: BrandTokens.space32),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BrandTokens.gutter,
                  ),
                  child: OutlinedButton(
                    key: const Key('settings_logout'),
                    onPressed: () => showLogoutDialog(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: BrandTokens.olive,
                      side: const BorderSide(
                        color: BrandTokens.olive,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BrandTokens.buttonBorderRadius,
                      ),
                    ),
                    child: Text(
                      context.tr('Wyloguj się'),
                      style: BrandText.button.copyWith(
                        color: BrandTokens.olive,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: BrandTokens.space12),
                Center(
                  child: TextButton(
                    key: const Key('settings_delete_account'),
                    onPressed: () => showDeleteAccountDialog(context),
                    style: TextButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BrandTokens.buttonBorderRadius,
                      ),
                    ),
                    child: Text(
                      context.tr('Usuń konto'),
                      style: BrandText.s.copyWith(
                        color: BrandTokens.action,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: BrandTokens.space8),
                Center(
                  child: Text(
                    'Coparentes · ${context.tr('wersja')} ${_versionLabel.isEmpty ? '…' : _versionLabel}',
                    style: BrandText.xs.copyWith(
                      color: BrandTokens.muted,
                      letterSpacing: 0,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(height: BrandTokens.space32),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}
