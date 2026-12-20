import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../data/models/user_consent.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/brand_text.dart';
import '../../theme/brand_tokens.dart';
import '../../utils/layout_utils.dart';
import '../../widgets/mobile_onboarding_chrome.dart';
import '../../widgets/registration_consent_panel.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';
import 'invite_partner_screen.dart';

class RegistrationDraft {
  final String name;
  final String email;
  final String password;
  final String workspaceName;

  /// UX label chosen at register (Mama/Tata). API role stays parentA.
  final bool isMama;

  const RegistrationDraft({
    required this.name,
    required this.email,
    required this.password,
    required this.workspaceName,
    required this.isMama,
  });
}

class ConsentRegistrationScreen extends StatefulWidget {
  final RegistrationDraft draft;

  const ConsentRegistrationScreen({
    super.key,
    required this.draft,
  });

  @override
  State<ConsentRegistrationScreen> createState() =>
      _ConsentRegistrationScreenState();
}

class _ConsentRegistrationScreenState extends State<ConsentRegistrationScreen> {
  late Map<ConsentType, bool> _selections;
  bool _submitting = false;
  bool _autofillCommitted = false;
  bool _settingsExpanded = true;

  @override
  void initState() {
    super.initState();
    _selections = defaultConsentSelections();
  }

  bool get _canSubmit => areRequiredConsentsGranted(_selections);

  String get _missingRequiredHint {
    if (_canSubmit) {
      return '';
    }
    return context.tr('Zaznacz wymagane zgody');
  }

  void _cancel() {
    TextInput.finishAutofillContext(shouldSave: false);
    Navigator.of(context).pop();
  }

  Future<void> _submit() async {
    if (!_canSubmit || _submitting) {
      return;
    }

    setState(() => _submitting = true);

    final appProvider = context.read<AppProvider>();
    final success = await appProvider.registerWorkspace(
      name: widget.draft.name,
      email: widget.draft.email,
      password: widget.draft.password,
      workspaceName: widget.draft.workspaceName,
      consents: _selections,
      isMama: widget.draft.isMama,
    );

    if (!mounted) {
      return;
    }

    if (!success) {
      setState(() => _submitting = false);
      TextInput.finishAutofillContext(shouldSave: false);
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            appProvider.authError ??
                context.tr('Nie udało się zakończyć rejestracji.'),
          ),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    _autofillCommitted = true;
    TextInput.finishAutofillContext(shouldSave: true);

    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const InvitePartnerScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildMobile(context);
  }

  Widget _buildMobile(BuildContext context) {
    return PopScope(
      canPop: !_submitting,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !_autofillCommitted) {
          TextInput.finishAutofillContext(shouldSave: false);
        }
      },
      child: Scaffold(
        backgroundColor: MobileOnboarding.pageBg,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: LayoutTokens.authConsentMax,
              ),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          OnboardingProgressHeader(
                            stepLabel: context.tr('Krok 2 z 2'),
                            progress: 1,
                            onBack: _submitting ? null : _cancel,
                          ),
                          const SizedBox(height: 18),
                          Text(
                            context.tr('Zgody'),
                            style:
                                BrandText.h2.copyWith(color: BrandTokens.ink),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: BrandTokens.paper,
                              borderRadius: BrandTokens.buttonBorderRadius,
                            ),
                            child: RegistrationConsentPanel(
                              selections: _selections,
                              onChanged: (next) =>
                                  setState(() => _selections = next),
                              settingsExpanded: _settingsExpanded,
                              onExpandSettings: () => setState(
                                () => _settingsExpanded = true,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          OnboardingInfoBox.trial(context),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!_canSubmit) ...[
                          Text(
                            _missingRequiredHint,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textHint,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        ElevatedButton(
                          key: const Key('consent_create_button'),
                          onPressed:
                              _canSubmit && !_submitting ? _submit : null,
                          style: MobileOnboarding.primaryButton(
                            enabled: _canSubmit && !_submitting,
                          ),
                          child: _submitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: BrandTokens.paper,
                                  ),
                                )
                              : Text(context.tr('Załóż konto')),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
