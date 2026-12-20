import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/country_profiles.dart';
import '../../../config/legal_config.dart';
import '../../../l10n/app_strings.dart';
import '../../../models/models.dart';
import '../../../providers/app_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/brand_tokens.dart';
import '../../../utils/app_snackbar.dart';
import '../../../utils/open_url.dart';
import '../../../widgets/language_flag.dart';
import '../../../screens/auth/child_onboarding_sheet.dart';
import '../widgets/change_password_sheet.dart';
import '../widgets/delete_account_sheet.dart';
import '../widgets/delete_child_password_dialog.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/email_invite_sheet.dart';
import '../widgets/parent_invite_actions_sheet.dart';

Future<void> showParentInviteActions(
  BuildContext context, {
  required String inviteCode,
}) async {
  final color = BrandTokens.action;
  final action = await ParentInviteActionsSheet.show(
    context,
    inviteCode: inviteCode,
    color: color,
  );
  if (!context.mounted || action == null) return;
  switch (action) {
    case ParentInviteAction.copy:
      await copyParentInviteCode(
        context,
        inviteCode: inviteCode,
        color: color,
      );
    case ParentInviteAction.sendEmail:
      showEmailInviteSheet(context);
  }
}

void showEmailInviteSheet(BuildContext context) {
  final inviteCode =
      context.read<AppProvider>().currentWorkspace?.inviteCode;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => EmailInviteSheet(
      color: BrandTokens.action,
      inviteCode: inviteCode,
    ),
  );
}

Future<void> copyInviteCode(BuildContext context, String inviteCode) {
  return copyParentInviteCode(
    context,
    inviteCode: inviteCode,
    color: BrandTokens.action,
  );
}

void showEditProfile(BuildContext context, AppUser? user) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => EditProfileSheet(user: user, color: BrandTokens.action),
  );
}

void showChangePasswordSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => const ChangePasswordSheet(color: BrandTokens.action),
  );
}

Future<void> showRenameWorkspace(BuildContext context) async {
  final ap = context.read<AppProvider>();
  // Controller lives inside the dialog State so it is not disposed while the
  // route exit animation still has a TextField listening (red screen).
  final name = await showDialog<String>(
    context: context,
    builder: (dialogContext) => _RenameWorkspaceDialog(
      initialName: ap.currentWorkspace?.name ?? '',
    ),
  );
  if (name == null || !context.mounted) return;
  final success = await ap.renameWorkspace(name);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showTopSnackBar(
    SnackBar(
      content: Text(
        success
            ? context.tr('Zapisano nazwę przestrzeni.')
            : (ap.authError ?? context.tr('Nie udało się zapisać.')),
      ),
      backgroundColor: success ? BrandTokens.action : AppTheme.errorColor,
    ),
  );
}

class _RenameWorkspaceDialog extends StatefulWidget {
  final String initialName;

  const _RenameWorkspaceDialog({required this.initialName});

  @override
  State<_RenameWorkspaceDialog> createState() => _RenameWorkspaceDialogState();
}

class _RenameWorkspaceDialogState extends State<_RenameWorkspaceDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr('Nazwa przestrzeni')),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: context.tr('Nazwa')),
        onSubmitted: (_) => Navigator.pop(context, _controller.text.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr('Anuluj')),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          style: ElevatedButton.styleFrom(backgroundColor: BrandTokens.action,
              shape: RoundedRectangleBorder(borderRadius: BrandTokens.buttonBorderRadius),
              ),
          child: Text(
            context.tr('Zapisz'),
            style: const TextStyle(color: BrandTokens.actionFg),
          ),
        ),
      ],
    );
  }
}

Future<void> showEditChild(
  BuildContext context,
  ChildProfile child,
) async {
  final ap = context.read<AppProvider>();
  final result = await showDialog<_EditChildResult>(
    context: context,
    builder: (_) => _EditChildDialog(child: child),
  );
  if (result == null || !context.mounted) return;

  final success = await ap.updateWorkspaceChild(
    childId: child.id,
    name: result.name,
    dateOfBirth: result.dateOfBirth,
    school: result.school,
  );
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showTopSnackBar(
    SnackBar(
      content: Text(
        success
            ? context.tr('Zapisano profil dziecka.')
            : (ap.authError ?? context.tr('Nie udało się zapisać.')),
      ),
      backgroundColor: success ? BrandTokens.action : AppTheme.errorColor,
    ),
  );
}

class _EditChildResult {
  final String name;
  final DateTime dateOfBirth;
  final String? school;

  const _EditChildResult({
    required this.name,
    required this.dateOfBirth,
    required this.school,
  });
}

class _EditChildDialog extends StatefulWidget {
  final ChildProfile child;

  const _EditChildDialog({required this.child});

  @override
  State<_EditChildDialog> createState() => _EditChildDialogState();
}

class _EditChildDialogState extends State<_EditChildDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _schoolController;
  late DateTime _dob;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.child.name);
    _schoolController = TextEditingController(text: widget.child.school ?? '');
    _dob = widget.child.dateOfBirth;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _schoolController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr('Edytuj dziecko')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: context.tr('Imię i nazwisko'),
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('Data urodzenia')),
            subtitle: Text(
              '${_dob.day.toString().padLeft(2, '0')}-'
              '${_dob.month.toString().padLeft(2, '0')}-'
              '${_dob.year}',
            ),
            trailing: const Icon(Icons.calendar_today_outlined),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _dob,
                firstDate: DateTime(DateTime.now().year - 25),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() => _dob = picked);
              }
            },
          ),
          TextField(
            controller: _schoolController,
            decoration: InputDecoration(
              labelText: context.tr('Szkoła (opcjonalnie)'),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr('Anuluj')),
        ),
        ElevatedButton(
          onPressed: () {
            final school = _schoolController.text.trim();
            Navigator.pop(
              context,
              _EditChildResult(
                name: _nameController.text.trim(),
                dateOfBirth: _dob,
                school: school.isEmpty ? null : school,
              ),
            );
          },
          style: ElevatedButton.styleFrom(backgroundColor: BrandTokens.action,
              shape: RoundedRectangleBorder(borderRadius: BrandTokens.buttonBorderRadius),
              ),
          child: Text(
            context.tr('Zapisz'),
            style: const TextStyle(color: BrandTokens.actionFg),
          ),
        ),
      ],
    );
  }
}

Future<void> confirmDeleteChild(
  BuildContext context,
  ChildProfile child,
) async {
  final ap = context.read<AppProvider>();
  final password = await showDeleteChildPasswordDialog(
    context,
    childName: child.name,
  );
  if (password == null || !context.mounted) return;
  final success = await ap.deleteWorkspaceChild(child.id, password: password);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showTopSnackBar(
    SnackBar(
      content: Text(
        success
            ? context.tr('Usunięto profil dziecka.')
            : (ap.authError ?? context.tr('Nie udało się usunąć.')),
      ),
      backgroundColor: success ? AppTheme.successColor : AppTheme.errorColor,
    ),
  );
}

Future<void> resetChildLoginPassword(
  BuildContext context, {
  required String childUserId,
}) async {
  final ap = context.read<AppProvider>();
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(context.tr('Zresetuj hasło logowania dziecka')),
      content: Text(
        context.tr(
          'Wyślemy link do ustawienia nowego hasła na e-mail obojga rodziców. '
          'Dziecko będzie musiało zalogować się nowym hasłem przy następnej okazji.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(context.tr('Anuluj')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(context.tr('Wyślij')),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  final ok = await ap.resetChildPassword(childUserId);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showTopSnackBar(
    SnackBar(
      content: Text(
        ok
            ? context.tr('Link wysłany na e-mail obojga rodziców.')
            : (ap.authError ??
                context.tr('Nie udało się zresetować hasła dziecka.')),
      ),
      backgroundColor: ok ? null : AppTheme.errorColor,
    ),
  );
}

void openAddChild(BuildContext context) {
  showChildOnboardingSheet(context);
}

void pickLanguage(BuildContext context) {
  final ap = context.read<AppProvider>();
  showModalBottomSheet(
    context: context,
    builder: (_) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final entry in const [
            (Locale('pl'), 'Polski', 'pl'),
            (Locale('en'), 'English', 'en'),
          ])
            ListTile(
              leading: LanguageFlag(languageCode: entry.$3, size: 28),
              title: Text(entry.$2),
              trailing: ap.language == entry.$1.languageCode
                  ? const Icon(Icons.check, color: BrandTokens.action)
                  : null,
              onTap: () {
                ap.setLocale(entry.$1);
                Navigator.pop(context);
              },
            ),
        ],
      ),
    ),
  );
}

void pickCountryProfile(BuildContext context) {
  final ap = context.read<AppProvider>();
  showModalBottomSheet(
    context: context,
    builder: (_) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final profile in CountryProfiles.all)
            ListTile(
              leading: const Icon(Icons.public, color: BrandTokens.action),
              title: Text('${profile.name} (${profile.code})'),
              subtitle: Text(
                '${profile.languageCode.toUpperCase()} · ${profile.currencyCode}',
              ),
              onTap: () {
                ap.setCountryProfile(profile.code);
                Navigator.pop(context);
              },
            ),
        ],
      ),
    ),
  );
}

void openSupportMailto({required String subject, required String body}) {
  final uri = Uri(
    scheme: 'mailto',
    path: LegalConfig.supportEmail,
    queryParameters: {
      'subject': subject,
      'body': body,
    },
  );
  openExternalUrl(uri.toString());
}

void showRodoExportDialog(BuildContext context) {
  final ap = context.read<AppProvider>();
  final email = ap.currentUser?.email ?? '';
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(context.tr('Eksport danych RODO')),
      content: Text(
        'Wyślemy wniosek o kopię Twoich danych (art. 20 RODO) na adres ${LegalConfig.supportEmail}. Odpowiemy na e-mail powiązany z kontem.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr('Anuluj')),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            openSupportMailto(
              subject: 'Wniosek o eksport danych RODO — Coparentes',
              body: 'Proszę o eksport moich danych osobowych.\n\n'
                  'E-mail konta: $email\n',
            );
          },
          style: ElevatedButton.styleFrom(backgroundColor: BrandTokens.action,
              shape: RoundedRectangleBorder(borderRadius: BrandTokens.buttonBorderRadius),
              ),
          child: Text(
            context.tr('Wyślij e-mail'),
            style: const TextStyle(color: BrandTokens.actionFg),
          ),
        ),
      ],
    ),
  );
}

void showLogoutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(context.tr('Wyloguj się')),
      content: Text(context.tr('Czy na pewno chcesz się wylogować z Coparentes?')),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr('Anuluj')),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
            context.read<AppProvider>().logout();
          },
          style: ElevatedButton.styleFrom(backgroundColor: BrandTokens.olive,
              shape: RoundedRectangleBorder(borderRadius: BrandTokens.buttonBorderRadius),
              ),
          child: Text(
            context.tr('Wyloguj'),
            style: const TextStyle(color: BrandTokens.creamLight),
          ),
        ),
      ],
    ),
  );
}

void showDeleteAccountDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(context.tr('Usuń konto')),
      content: Text(
        context.tr(
          'Ta operacja jest nieodwracalna. Twoje konto zostanie trwale usunięte, nie będziesz mógł się już zalogować. Historia wiadomości i wspólnych danych (kalendarz, wydatki, dokumenty) zostanie zachowana dla drugiego rodzica, ale bez możliwości przypisania jej do Ciebie z powrotem.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(context.tr('Anuluj')),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) =>
                  const DeleteAccountSheet(color: BrandTokens.action),
            );
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor,
              shape: RoundedRectangleBorder(borderRadius: BrandTokens.buttonBorderRadius),
              ),
          child: Text(
            context.tr('Kontynuuj'),
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    ),
  );
}

String formatInviteExpiry(DateTime expiresAt) {
  final local = expiresAt.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final year = local.year;
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$day.$month.$year $hour:$minute';
}

String formatJoinedDate(DateTime createdAt) {
  final local = createdAt.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day.$month.${local.year}';
}

String capitalizeRoleLabel(String raw) {
  if (raw.isEmpty) return raw;
  return '${raw[0].toUpperCase()}${raw.substring(1)}';
}
