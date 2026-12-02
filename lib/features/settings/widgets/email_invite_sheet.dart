import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_text.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:coparentes/utils/app_snackbar.dart';

class EmailInviteSheet extends StatefulWidget {
  final Color color;

  /// Optional workspace invite code for the in-sheet "Skopiuj" action.
  final String? inviteCode;

  const EmailInviteSheet({
    required this.color,
    this.inviteCode,
  });

  @override
  State<EmailInviteSheet> createState() => EmailInviteSheetState();
}

class EmailInviteSheetState extends State<EmailInviteSheet> {
  final _emailController = TextEditingController();
  bool _submitting = false;
  List<EmailInvite> _invites = const [];
  bool _loadingInvites = true;

  @override
  void initState() {
    super.initState();
    _loadInvites();
  }

  Future<void> _loadInvites() async {
    try {
      final invites = await context.read<AppProvider>().getSentEmailInvites();
      if (mounted) {
        setState(() {
          _invites = invites;
          _loadingInvites = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loadingInvites = false);
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  /// Best-effort only — never block the UI on mailto (Safari/web can hang).
  void _tryOpenMailto({
    required String email,
    required String inviteCode,
    required String workspaceName,
  }) {
    final subject = Uri.encodeComponent('Zaproszenie do Coparentes');
    final body = Uri.encodeComponent(
      'Cześć!\n\n'
      'Zapraszam Cię do wspólnej przestrzeni „$workspaceName” w Coparentes.\n\n'
      'Kod dołączenia: $inviteCode\n\n'
      '1. Otwórz https://getcoparentes.app\n'
      '2. Wybierz zakładkę Zaproszenie\n'
      '3. Wpisz kod i załóż konto\n\n'
      'Do zobaczenia w aplikacji!',
    );
    final uri = Uri.parse('mailto:$email?subject=$subject&body=$body');
    unawaited(
      launchUrl(uri, mode: LaunchMode.externalApplication).timeout(
        const Duration(seconds: 2),
        onTimeout: () => false,
      ).catchError((_) => false),
    );
  }

  String _resolveInviteCode() {
    final fromWidget = (widget.inviteCode ?? '').trim();
    if (fromWidget.isNotEmpty) return fromWidget;
    return (context.read<AppProvider>().currentWorkspace?.inviteCode ?? '')
        .trim();
  }

  Future<void> _copyInviteCode() async {
    final code = _resolveInviteCode();
    if (code.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showTopSnackBar(
      SnackBar(
        content: Text('Kod zaproszenia skopiowany: $code'),
        backgroundColor: widget.color,
      ),
    );
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || _submitting) {
      return;
    }

    setState(() => _submitting = true);

    var message = 'Nie udało się wysłać zaproszenia.';
    var success = false;
    final ap = context.read<AppProvider>();

    try {
      final result = await ap.sendEmailInvite(email).timeout(
            const Duration(seconds: 20),
          );

      if (result == null) {
        message = ap.authError ?? message;
        return;
      }

      final code = (result.inviteCode ?? ap.currentWorkspace?.inviteCode ?? '')
          .trim();
      final workspaceName = ap.currentWorkspace?.name ?? 'Coparentes';

      if (result.emailSent) {
        message = 'Wysłane ✓ Zaproszenie z kodem poszło na $email';
        success = true;
        _emailController.clear();
      } else if (code.isNotEmpty) {
        await Clipboard.setData(ClipboardData(text: code));
        // Never await mailto — on Safari/Flutter web it can hang forever.
        _tryOpenMailto(
          email: email,
          inviteCode: code,
          workspaceName: workspaceName,
        );
        message =
            'Wysłane ✓ Kod $code skopiowany — wklej go w e-mailu do partnera '
            '(lub wyślij z otwartego klienta poczty).';
        success = true;
        _emailController.clear();
      } else {
        message = 'Zaproszenie zapisane, ale brak kodu do wysłania.';
      }

      await _loadInvites();
    } on TimeoutException {
      message = 'Serwer nie odpowiedział na czas. Spróbuj ponownie.';
    } catch (_) {
      message = ap.authError ?? message;
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showTopSnackBar(
      SnackBar(
        content: Text(context.tr(message)),
        backgroundColor:
            success ? AppTheme.successColor : AppTheme.errorColor,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Zaproś partnera e-mailem'),
            style: BrandText.bodyStrong.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr(
              'Wyślemy kod dołączenia na podany adres. Jeśli automatyczna wysyłka nie zadziała, kod trafi do schowka — wklej go w mailu.',
            ),
            style: BrandText.small.copyWith(color: BrandTokens.muted),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) {
              if (!_submitting) {
                _submit();
              }
            },
            decoration: InputDecoration(
              labelText: context.tr('E-mail partnera'),
              prefixIcon: const Icon(Icons.email_outlined),
              filled: true,
              fillColor: BrandTokens.paper,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(BrandTokens.radius),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: BrandTokens.tap,
            child: ElevatedButton(
              onPressed: _submitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: BrandTokens.action,
                foregroundColor: BrandTokens.actionFg,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(BrandTokens.radius),
                ),
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: BrandTokens.actionFg,
                      ),
                    )
                  : Text(context.tr('Wyślij zaproszenie')),
            ),
          ),
          if (_resolveInviteCode().isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: BrandTokens.tap,
              child: OutlinedButton.icon(
                key: const Key('email_invite_copy_code'),
                onPressed: _submitting ? null : _copyInviteCode,
                style: OutlinedButton.styleFrom(
                  foregroundColor: BrandTokens.olive,
                  side: BrandTokens.line,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(BrandTokens.radius),
                  ),
                ),
                icon: const Icon(Icons.copy_outlined),
                label: Text(context.tr('Skopiuj')),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            context.tr('Ostatnie zaproszenia'),
            style: BrandText.bodyStrong,
          ),
          const SizedBox(height: 8),
          if (_loadingInvites)
            const Center(child: CircularProgressIndicator())
          else if (_invites.isEmpty)
            Text(
              context.tr('Brak wysłanych zaproszeń.'),
              style: BrandText.small.copyWith(color: BrandTokens.muted),
            )
          else
            ..._invites.take(5).map(
                  (invite) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      _inviteStatusIcon(invite.status),
                      size: 20,
                      color: _inviteStatusColor(invite.status),
                    ),
                    title: Text(
                      invite.email,
                      style: const TextStyle(fontSize: 14),
                    ),
                    subtitle: Text(
                      _inviteStatusLabel(invite.status),
                      style: TextStyle(
                        fontSize: 12,
                        color: _inviteStatusColor(invite.status),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

String _inviteStatusLabel(String status) {
  switch (status.toUpperCase()) {
    case 'PENDING':
      return 'Wysłane — oczekuje na dołączenie';
    case 'ACCEPTED':
      return 'Zaakceptowane';
    case 'EXPIRED':
      return 'Wygasłe';
    default:
      return status;
  }
}

IconData _inviteStatusIcon(String status) {
  switch (status.toUpperCase()) {
    case 'PENDING':
      return Icons.mark_email_read_outlined;
    case 'ACCEPTED':
      return Icons.check_circle_outline;
    case 'EXPIRED':
      return Icons.timer_off_outlined;
    default:
      return Icons.mail_outline;
  }
}

Color _inviteStatusColor(String status) {
  switch (status.toUpperCase()) {
    case 'PENDING':
      return AppTheme.successColor;
    case 'ACCEPTED':
      return AppTheme.primaryTeal;
    case 'EXPIRED':
      return AppTheme.warningColor;
    default:
      return AppTheme.textSecondary;
  }
}
