import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../config/app_environment.dart';
import '../../data/api/app_api_client.dart';
import '../../data/repositories/auth_repository.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../providers/offline_sync_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/brand_text.dart';
import '../../theme/brand_tokens.dart';
import '../../utils/client_platform.dart';
import '../../utils/password_normalization.dart';
import '../../widgets/brand_button.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/language_flag.dart';
import '../../widgets/mobile_onboarding_chrome.dart';
import 'consent_registration_screen.dart';
import 'join_parent_flow_screen.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';

bool get _isMobileUi => !kIsWeb && isMobileClientPlatform;

/// Stage 6 login shell — brand tokens / typography (presentation only).
TextStyle _loginSans({
  double? fontSize,
  FontWeight? fontWeight,
  Color? color,
  double? height,
  double? letterSpacing,
}) {
  return BrandText.body.copyWith(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color ?? BrandTokens.ink,
    height: height,
    letterSpacing: letterSpacing,
  );
}

enum _AuthMode { login, register, join, joinChild }

enum _Audience { adult, child }

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  _AuthMode _mode = _AuthMode.login;
  _Audience _audience = _Audience.adult;
  final _nameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _workspaceController = TextEditingController();
  final _inviteCodeController = TextEditingController();
  final _childInviteCodeController = TextEditingController();
  final _childLoginController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _submitting = false;
  bool _showSubmittingHint = false;
  Timer? _submittingHintTimer;
  bool _registerIsMama = true;
  bool _demoPickerOpen = false;
  bool? _backendReachable;
  ChildJoinPreview? _childJoinPreview;
  bool _loadingChildPreview = false;
  DateTime? _childDateOfBirth;

  bool _obscureLoginPassword = true;

  static bool _isLocalSmokeApi(String baseUrl) {
    final u = baseUrl.toLowerCase();
    return u.contains('localhost') ||
        u.contains('127.0.0.1') ||
        u.contains('192.168.') ||
        u.contains('10.0.') ||
        u.contains(':3000');
  }

  @override
  void initState() {
    super.initState();
    // Local F3 smoke: prefill in debug/profile (home-screen launches use profile).
    if (!kReleaseMode && _isLocalSmokeApi(AppEnvironment.apiBaseUrl)) {
      _emailController.text = 'f3smoke@example.com';
      _passwordController.text = 'Test1234!';
    }
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _checkBackendReachability());
  }

  Future<void> _checkBackendReachability() async {
    final client = AppApiClient(baseUrl: AppEnvironment.apiBaseUrl);
    try {
      final ok = await client.pingHealth();
      if (!mounted) {
        return;
      }
      setState(() => _backendReachable = ok);
      if (!ok) {
        _showMessage(
          'Backend niedostępny pod adresem ${AppEnvironment.apiBaseUrl}. '
          'Sprawdź Netlify → COPARENTES_API_BASE_URL.',
        );
      }
    } finally {
      client.dispose();
    }
  }

  @override
  void dispose() {
    _submittingHintTimer?.cancel();
    _nameController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _workspaceController.dispose();
    _inviteCodeController.dispose();
    _childInviteCodeController.dispose();
    _childLoginController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _formatDob(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';

  void _setSubmitting(bool value) {
    _submittingHintTimer?.cancel();
    _submittingHintTimer = null;
    if (!value) {
      setState(() {
        _submitting = false;
        _showSubmittingHint = false;
      });
      return;
    }
    setState(() {
      _submitting = true;
      _showSubmittingHint = false;
    });
    _submittingHintTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted || !_submitting) {
        return;
      }
      setState(() => _showSubmittingHint = true);
    });
  }

  String get _composedRegisterName {
    final first = _firstNameController.text.trim();
    final last = _lastNameController.text.trim();
    return '$first $last'.trim();
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final authError = appProvider.authError;

    // Fonts are scoped via _loginPoppins / _loginInter on this screen only.
    return Scaffold(
      backgroundColor: BrandTokens.bg,
      body: BrandBackdrop(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, viewport) {
              // wzor HTML: max-width 860 → 1 kolumna. U Ciebie okno ~1024 —
              // dwie kolumny OK, ale poniżej 900 px stack.
              final narrow = viewport.maxWidth < 900;
              final short = viewport.maxHeight < 820;
              final sidePad = narrow ? 16.0 : 24.0;
              final offlineBanner =
                  context.watch<OfflineSyncProvider>().showBanner;
              // Banner offline jest overlay — zostaw miejsce pod logo.
              final topPad = (offlineBanner ? 56.0 : 0.0) +
                  (narrow ? 24.0 : (short ? 20.0 : 40.0));
              final bottomPad = 32.0;
              // wzor .page: 560 + 36 + 690 ≈ 1286
              final contentWidth =
                  (viewport.maxWidth - sidePad * 2).clamp(0.0, 1286.0);
              final intro = _BrandIntroCard(
                compact: narrow,
                short: short,
                demoPickerOpen: _demoPickerOpen,
                onDemoHorseTap: _submitting
                    ? null
                    : () => setState(
                          () => _demoPickerOpen = !_demoPickerOpen,
                        ),
                onDemoRoleSelected: _submitting ? null : _enterDemoRole,
              );
              final form = BrandCard(
                            padding: EdgeInsets.fromLTRB(
                              narrow ? 20 : 40,
                              narrow ? 24 : 40,
                              narrow ? 20 : 40,
                              narrow ? 24 : 36,
                            ),
                            borderRadius: BrandTokens.radius,
                            border: const Border.fromBorderSide(BrandTokens.line),
                            boxShadow: const [],
                            child: CallbackShortcuts(
                              bindings: {
                                const SingleActivator(LogicalKeyboardKey.enter):
                                    _submitIfIdle,
                                const SingleActivator(
                                  LogicalKeyboardKey.numpadEnter,
                                ): _submitIfIdle,
                              },
                              child: Focus(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _ModeSelector(
                                      mode: _mode == _AuthMode.joinChild
                                          ? _AuthMode.join
                                          : _mode,
                                      onChanged: (mode) => setState(() {
                                        _childJoinPreview = null;
                                        if (mode == _AuthMode.register) {
                                          _audience = _Audience.adult;
                                          _mode = mode;
                                        } else if (mode == _AuthMode.join &&
                                            _audience == _Audience.child) {
                                          _mode = _AuthMode.joinChild;
                                        } else {
                                          _mode = mode;
                                        }
                                      }),
                                    ),
                                    if (_mode == _AuthMode.login ||
                                        _mode == _AuthMode.join ||
                                        _mode == _AuthMode.joinChild) ...[
                                      const SizedBox(height: 14),
                                      Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: BrandTokens.creamLight,
                                          borderRadius: BorderRadius.circular(
                                            BrandTokens.radius,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: _RoleChoiceChip(
                                                label: context.tr('Dorosły'),
                                                selected: _audience ==
                                                    _Audience.adult,
                                                onTap: () => setState(() {
                                                  _audience = _Audience.adult;
                                                  if (_mode ==
                                                      _AuthMode.joinChild) {
                                                    _mode = _AuthMode.join;
                                                  }
                                                  _childJoinPreview = null;
                                                }),
                                              ),
                                            ),
                                            Expanded(
                                              child: _RoleChoiceChip(
                                                label: context.tr('Dziecko'),
                                                selected: _audience ==
                                                    _Audience.child,
                                                onTap: () => setState(() {
                                                  _audience = _Audience.child;
                                                  if (_mode ==
                                                      _AuthMode.join) {
                                                    _mode =
                                                        _AuthMode.joinChild;
                                                  }
                                                  _childJoinPreview = null;
                                                }),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 16),
                                    if (_backendReachable == false) ...[
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.warningColor
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(BrandTokens.radius),
                                          border: Border.all(
                                            color: AppTheme.warningColor
                                                .withValues(alpha: 0.35),
                                          ),
                                        ),
                                        child: Text(
                                          'Serwer API niedostępny (${AppEnvironment.apiBaseUrl}). Rejestracja i logowanie nie zadziałają, dopóki backend nie odpowiada.',
                                          style: _loginSans(
                                            color: AppTheme.warningColor,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            height: 1.35,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                    if (!kReleaseMode &&
                                        _isLocalSmokeApi(
                                            AppEnvironment.apiBaseUrl)) ...[
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: BrandTokens.plus
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(BrandTokens.radius),
                                          border: Border.all(
                                            color: BrandTokens.plus
                                                .withValues(alpha: 0.35),
                                          ),
                                        ),
                                        child: Text(
                                          'F3 smoke (lokalne API):\nf3smoke@example.com / Test1234!\n${AppEnvironment.apiBaseUrl}',
                                          style: _loginSans(
                                            color: BrandTokens.plus,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            height: 1.35,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                    ..._buildModeFields(),
                                    if (authError != null) ...[
                                      const SizedBox(height: 6),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: AppTheme.coralColor
                                              .withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(BrandTokens.radius),
                                          border: Border.all(
                                            color: AppTheme.coralColor
                                                .withValues(alpha: 0.18),
                                          ),
                                        ),
                                        child: Text(
                                          authError,
                                          style: _loginSans(
                                            color: AppTheme.errorColor,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 16),
                                    _LoginPrimaryButton(
                                      onPressed:
                                          _submitting ? null : _submit,
                                      child: _submitting
                                          ? Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const SizedBox(
                                                  width: 18,
                                                  height: 18,
                                                  child:
                                                      CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                if (_showSubmittingHint) ...[
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    context.tr(
                                                      'To może potrwać chwilę...',
                                                    ),
                                                    style: _loginSans(
                                                      color: Colors.white,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            )
                                          : Text(
                                              _buttonLabel(_mode),
                                              style: _loginSans(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 17,
                                                color: Colors.white,
                                              ),
                                            ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );

                    final showDebugBanner = kDebugMode &&
                        !const bool.fromEnvironment(
                          'COPARENTES_HIDE_DEBUG_BANNER',
                        );
                    final debugBanner = showDebugBanner
                        ? Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppTheme.yellowColor
                                  .withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(BrandTokens.radius),
                              border: Border.all(
                                color: AppTheme.yellowColor
                                    .withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              context.tr(
                                'Lokalny tryb debug jest aktywny. Użyj własnych danych seed skonfigurowanych po stronie backendu deweloperskiego.',
                              ),
                              style: _loginSans(
                                fontSize: 12,
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        : null;

                    final pageBody = narrow
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              intro,
                              const SizedBox(height: 16),
                              form,
                              if (debugBanner != null) ...[
                                const SizedBox(height: 16),
                                debugBanner,
                              ],
                            ],
                          )
                        : Row(
                            // wzor: grid 560 / 690
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(flex: 560, child: intro),
                              SizedBox(
                                width: contentWidth < 1100 ? 22 : 36,
                              ),
                              Expanded(
                                flex: 690,
                                child: Align(
                                  alignment: Alignment.center,
                                  child: form,
                                ),
                              ),
                            ],
                          );

                    final minBodyHeight = (viewport.maxHeight -
                            topPad -
                            bottomPad)
                        .clamp(0.0, double.infinity);

                    return Stack(
                      children: [
                        Positioned.fill(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(
                              sidePad,
                              topPad,
                              sidePad,
                              bottomPad,
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: minBodyHeight,
                                maxWidth: contentWidth,
                              ),
                              child: Center(
                                child: SizedBox(
                                  width: contentWidth,
                                  child: pageBody,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: offlineBanner ? 52 : 8,
                          right: 12,
                          child: _StartLanguageButton(
                            languageCode: appProvider.language,
                            onPick: () =>
                                _pickLanguage(context, appProvider),
                          ),
                        ),
                      ],
                    );
            },
          ),
        ),
      ),
    );
  }

  void _pickLanguage(BuildContext context, AppProvider ap) {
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
                    ? const Icon(Icons.check, color: AppTheme.primaryTeal)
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

  List<Widget> _buildModeFields() {
    switch (_mode) {
      case _AuthMode.login:
        if (_audience == _Audience.child) {
          return [
            _Field(
              controller: _childLoginController,
              label: context.tr('Login'),
              hint: context.tr('Imię użyte przy pierwszym dołączeniu'),
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => FocusScope.of(context).nextFocus(),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Data urodzenia')),
              subtitle: Text(
                _childDateOfBirth == null
                    ? context.tr('Wybierz datę (DD-MM-RRRR)')
                    : _formatDob(_childDateOfBirth!),
              ),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _pickChildDateOfBirth,
            ),
            _Field(
              controller: _passwordController,
              label: context.tr('Hasło'),
              hint: context.tr('Minimum 8 znaków'),
              obscureText: _obscureLoginPassword,
              keyboardType: TextInputType.visiblePassword,
              autofillHints: null,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => _submitIfIdle(),
              onToggleObscure: () => setState(
                () => _obscureLoginPassword = !_obscureLoginPassword,
              ),
            ),
          ];
        }
        // Web: autofillHints: null → AutofillConfiguration.disabled →
        // autocomplete="off". Empty list [] does NOT disable (still enabled).
        // Browsers may still offer to save when type=password; Flutter cannot
        // fully suppress that.
        return [
          _Field(
            controller: _emailController,
            label: 'E-mail',
            hint: 'twoj@email.pl',
            keyboardType: TextInputType.emailAddress,
            autofillHints: null,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => FocusScope.of(context).nextFocus(),
          ),
          _Field(
            controller: _passwordController,
            label: context.tr('Hasło'),
            hint: context.tr('Hasło lub 12 cyfr z maila'),
            obscureText: _obscureLoginPassword,
            keyboardType: TextInputType.visiblePassword,
            autofillHints: null,
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => _submitIfIdle(),
            onToggleObscure: () => setState(
              () => _obscureLoginPassword = !_obscureLoginPassword,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: _ForgotPasswordButton(
              onPressed: _submitting ? null : _showForgotPasswordDialog,
              label: context.tr('Nie pamiętam hasła'),
            ),
          ),
          const SizedBox(height: 4),
        ];
      case _AuthMode.register:
        // AutofillGroup stays mounted while ConsentRegistrationScreen is pushed
        // on top. onDisposeAction.cancel avoids browser save on leave/cancel;
        // ConsentRegistrationScreen calls finishAutofillContext(shouldSave: true)
        // only after a successful "Utwórz".
        return [
          if (_isMobileUi) ...[
            OnboardingProgressHeader(
              stepLabel: context.tr('Krok 1 z 2'),
              progress: 0.5,
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('O Tobie'),
              style: BrandText.h2.copyWith(color: BrandTokens.ink),
            ),
            const SizedBox(height: 14),
          ],
          AutofillGroup(
            onDisposeAction: AutofillContextAction.cancel,
            child: Column(
              children: [
                _Field(
                  controller: _firstNameController,
                  label: context.tr('Imię'),
                  hint: 'np. Anna',
                  autofillHints: const [AutofillHints.givenName],
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => FocusScope.of(context).nextFocus(),
                ),
                _Field(
                  controller: _lastNameController,
                  label: context.tr('Nazwisko'),
                  hint: 'np. Kowalska',
                  autofillHints: const [AutofillHints.familyName],
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => FocusScope.of(context).nextFocus(),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      context.tr('Jestem'),
                      style: _loginSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: BrandTokens.muted,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: _isMobileUi
                            ? OnboardingRoleChip(
                                label: context.tr('Mamą'),
                                selected: _registerIsMama,
                                onTap: () =>
                                    setState(() => _registerIsMama = true),
                              )
                            : _RoleChoiceChip(
                                label: context.tr('Mamą'),
                                selected: _registerIsMama,
                                onTap: () =>
                                    setState(() => _registerIsMama = true),
                              ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _isMobileUi
                            ? OnboardingRoleChip(
                                label: context.tr('Tatą'),
                                selected: !_registerIsMama,
                                onTap: () =>
                                    setState(() => _registerIsMama = false),
                              )
                            : _RoleChoiceChip(
                                label: context.tr('Tatą'),
                                selected: !_registerIsMama,
                                onTap: () =>
                                    setState(() => _registerIsMama = false),
                              ),
                      ),
                    ],
                  ),
                ),
                if (!_isMobileUi)
                  _Field(
                    controller: _workspaceController,
                    label: context.tr('Nazwa przestrzeni'),
                    hint: 'np. Rodzina Kowalska',
                    autofillHints: const [AutofillHints.organizationName],
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => FocusScope.of(context).nextFocus(),
                  ),
                _Field(
                  controller: _emailController,
                  label: 'E-mail',
                  hint: 'twoj@email.pl',
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => FocusScope.of(context).nextFocus(),
                ),
                _Field(
                  controller: _passwordController,
                  label: context.tr('Hasło'),
                  hint: context.tr('Minimum 8 znaków'),
                  obscureText: true,
                  keyboardType: TextInputType.visiblePassword,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.go,
                  onSubmitted: (_) => _submitIfIdle(),
                ),
              ],
            ),
          ),
        ];
      case _AuthMode.join:
        if (_isMobileUi) {
          return [
            Text(
              context.tr(
                'Dołączanie dorosłego odbywa się w osobnych krokach — jedna czynność na ekran.',
              ),
              style: const TextStyle(
                fontSize: 13,
                height: 1.35,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
          ];
        }
        return [
          _Field(
            controller: _inviteCodeController,
            label: context.tr('Kod zaproszenia do przestrzeni'),
            hint: 'np. RODZINA-AB12',
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => FocusScope.of(context).nextFocus(),
          ),
          _Field(
            controller: _nameController,
            label: context.tr('Imię i nazwisko'),
            hint: 'np. Marek Kowalski',
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => FocusScope.of(context).nextFocus(),
          ),
          _Field(
            controller: _emailController,
            label: 'E-mail',
            hint: 'twoj@email.pl',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => FocusScope.of(context).nextFocus(),
          ),
          _Field(
            controller: _passwordController,
            label: context.tr('Hasło'),
            hint: context.tr('Minimum 8 znaków'),
            obscureText: true,
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => _submitIfIdle(),
          ),
        ];
      case _AuthMode.joinChild:
        return [
          _Field(
            controller: _childInviteCodeController,
            label: context.tr('Kod zaproszenia dziecka'),
            hint: 'np. DZIECIKOWAL2026',
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => FocusScope.of(context).nextFocus(),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _loadingChildPreview ? null : _loadChildPreview,
              child: _loadingChildPreview
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.tr('Sprawdź kod')),
            ),
          ),
          if (_childJoinPreview != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.childColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(BrandTokens.radius),
                border: Border.all(
                  color: AppTheme.childColor.withValues(alpha: 0.2),
                ),
              ),
              child: Text(
                'Rodzina: ${_childJoinPreview!.workspaceName}',
                style: _loginSans(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
            SizedBox(height: 8),
            Text(context.tr('Podaj datę urodzenia z profilu dodanego przez rodzica.'),
              style: _loginSans(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
            SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Data urodzenia')),
              subtitle: Text(
                _childDateOfBirth == null
                    ? context.tr('Wybierz datę (DD-MM-RRRR)')
                    : _formatDob(_childDateOfBirth!),
              ),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _pickChildDateOfBirth,
            ),
          ],
          _Field(
            controller: _nameController,
            label: context.tr('Login (imię przy pierwszym dołączeniu)'),
            hint: 'np. Zosia',
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => FocusScope.of(context).nextFocus(),
          ),
          _Field(
            controller: _passwordController,
            label: context.tr('Hasło'),
            hint: context.tr('Minimum 8 znaków'),
            obscureText: true,
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => _submitIfIdle(),
          ),
        ];
    }
  }

  Future<void> _pickChildDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _childDateOfBirth ?? DateTime(now.year - 8, 6, 1),
      firstDate: DateTime(now.year - 25),
      lastDate: now,
      helpText: 'Twoja data urodzenia (DD-MM-RRRR)',
    );

    if (picked != null) {
      setState(() => _childDateOfBirth = picked);
    }
  }

  Future<void> _loadChildPreview() async {
    final code = _childInviteCodeController.text.trim();
    if (code.length < 6) {
      _showMessage('Kod zaproszenia dziecka musi mieć co najmniej 6 znaków.');
      return;
    }

    setState(() {
      _loadingChildPreview = true;
      _childJoinPreview = null;
    });

    final preview = await context.read<AppProvider>().getChildJoinPreview(code);

    if (!mounted) {
      return;
    }

    setState(() {
      _loadingChildPreview = false;
      _childJoinPreview = preview;
    });

    if (preview == null) {
      _showMessage('Nie znaleziono rodziny dla tego kodu.');
    } else if (preview.children.isEmpty) {
      _showMessage(
        'Brak profili dzieci. Poproś rodzica o dodanie Twojego profilu.',
      );
    }
  }

  void _submitIfIdle() {
    if (_submitting) {
      return;
    }
    _submit();
  }

  Future<void> _showForgotPasswordDialog() async {
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return _ForgotPasswordDialog(
          initialEmail: _emailController.text.trim(),
          onSubmit: (email) =>
              dialogContext.read<AppProvider>().requestPasswordReset(email),
          authErrorOf: (ctx) => ctx.read<AppProvider>().authError,
        );
      },
    );

    if (!mounted || result == null) {
      return;
    }
    _emailController.text = result;
    _passwordController.clear();
    setState(() => _obscureLoginPassword = false);
    ScaffoldMessenger.of(context).showTopSnackBar(
      SnackBar(
        content: Text(
          context.tr(
            'Sprawdź swoją skrzynkę e-mail i kliknij w link, aby ustawić nowe hasło.',
          ),
        ),
        backgroundColor: AppTheme.successColor,
        duration: const Duration(seconds: 8),
      ),
    );
  }

  Future<void> _submit() async {
    final appProvider = context.read<AppProvider>();

    // Mobile parent-join is a dedicated multi-step flow — no fields on this screen.
    if (_mode == _AuthMode.join && _isMobileUi) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const JoinParentFlowScreen(),
        ),
      );
      return;
    }

    final email = _emailController.text.trim();
    final password = normalizePassword(_passwordController.text);

    final isChildLogin =
        _mode == _AuthMode.login && _audience == _Audience.child;
    final isChildJoin = _mode == _AuthMode.joinChild;

    if (isChildLogin || isChildJoin) {
      if (password.isEmpty) {
        _showMessage('Uzupełnij hasło.');
        return;
      }
    } else if (email.isEmpty || password.isEmpty) {
      _showMessage('Uzupełnij e-mail i hasło.');
      return;
    }

    final lengthError = validateNormalizedPasswordLength(password);
    if (lengthError != null) {
      _showMessage(lengthError);
      return;
    }

    if (_mode == _AuthMode.register) {
      final name = _composedRegisterName;
      if (_firstNameController.text.trim().length < 2 ||
          _lastNameController.text.trim().length < 2) {
        _showMessage('Uzupełnij imię i nazwisko (min. 2 znaki każde).');
        return;
      }
      if (name.length < 2) {
        _showMessage('Imię i nazwisko musi mieć co najmniej 2 znaki.');
        return;
      }
      final workspaceName = _isMobileUi
          ? 'Nasza przestrzeń'
          : _workspaceController.text.trim();
      if (workspaceName.length < 2) {
        _showMessage('Nazwa przestrzeni musi mieć co najmniej 2 znaki.');
        return;
      }
      // Mama/Tata is UX-only for labels — first registrant remains parentA on API.
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ConsentRegistrationScreen(
            draft: RegistrationDraft(
              name: name,
              email: email,
              password: password,
              workspaceName: workspaceName,
              isMama: _registerIsMama,
            ),
          ),
        ),
      );
      return;
    }

    if (_mode == _AuthMode.join) {
      final name = _nameController.text.trim();
      if (name.length < 2) {
        _showMessage('Imię i nazwisko musi mieć co najmniej 2 znaki.');
        return;
      }
      final inviteCode = _inviteCodeController.text.trim();
      if (inviteCode.length < 6) {
        _showMessage('Kod zaproszenia musi mieć co najmniej 6 znaków.');
        return;
      }
    }

    if (isChildLogin) {
      if (_childLoginController.text.trim().length < 2) {
        _showMessage('Podaj login (min. 2 znaki).');
        return;
      }
      if (_childDateOfBirth == null) {
        _showMessage('Wybierz datę urodzenia.');
        return;
      }
    }

    if (isChildJoin) {
      final childInviteCode = _childInviteCodeController.text.trim();
      if (childInviteCode.length < 6) {
        _showMessage('Kod zaproszenia dziecka musi mieć co najmniej 6 znaków.');
        return;
      }
      if (_childJoinPreview == null) {
        _showMessage('Najpierw sprawdź kod zaproszenia dziecka.');
        return;
      }
      if (_childDateOfBirth == null) {
        _showMessage('Wybierz datę urodzenia.');
        return;
      }
      if (_childDateOfBirth!.isAfter(DateTime.now())) {
        _showMessage('Data urodzenia nie może być w przyszłości.');
        return;
      }
    }

    _setSubmitting(true);

    bool success;
    switch (_mode) {
      case _AuthMode.login:
        if (isChildLogin) {
          success = await appProvider.loginChildAccount(
            login: _childLoginController.text.trim(),
            password: password,
            dateOfBirth: _childDateOfBirth!,
          );
        } else {
          success = await appProvider.login(email: email, password: password);
        }
        break;
      case _AuthMode.register:
        success = false;
        break;
      case _AuthMode.join:
        success = await appProvider.joinWorkspace(
          name: _nameController.text.trim(),
          email: email,
          password: password,
          inviteCode: _inviteCodeController.text.trim(),
        );
        break;
      case _AuthMode.joinChild:
        success = await appProvider.accessChildAccount(
          password: password,
          childInviteCode: _childInviteCodeController.text.trim(),
          dateOfBirth: _childDateOfBirth!,
          name: _nameController.text.trim().isEmpty
              ? null
              : _nameController.text.trim(),
        );
        break;
    }

    if (!mounted) {
      return;
    }

    _setSubmitting(false);

    if (!success) {
      _showMessage(appProvider.authError ?? 'Operacja nie powiodła się.');
    }
  }

  Future<void> _enterDemoRole(UserRole role) async {
    _setSubmitting(true);
    await context.read<AppProvider>().enterDemoRole(role);
    if (!mounted) {
      return;
    }
    _setSubmitting(false);
  }

  void _showMessage(String message) {
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).showTopSnackBar(
      SnackBar(content: Text(context.tr(message))),
    );
  }

  String _buttonLabel(_AuthMode mode) {
    switch (mode) {
      case _AuthMode.login:
        return context.tr('Zaloguj');
      case _AuthMode.register:
        return context.tr(_isMobileUi ? 'Dalej' : 'Zarejestruj');
      case _AuthMode.join:
        return context.tr(_isMobileUi ? 'Dalej' : 'Dołącz');
      case _AuthMode.joinChild:
        return context.tr('Wejdź');
    }
  }
}


class _BrandIntroCard extends StatelessWidget {
  final bool compact;
  final bool short;
  final bool demoPickerOpen;
  final VoidCallback? onDemoHorseTap;
  final Future<void> Function(UserRole role)? onDemoRoleSelected;

  const _BrandIntroCard({
    required this.compact,
    this.short = false,
    required this.demoPickerOpen,
    required this.onDemoHorseTap,
    required this.onDemoRoleSelected,
  });

  @override
  Widget build(BuildContext context) {
    final featureGap = short ? 14.0 : 24.0;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 4 : 8,
        vertical: compact ? 8 : (short ? 8 : 20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BrandLogo(
            width: compact ? 200 : 240,
            height: compact ? 40 : (short ? 48 : 58),
          ),
          SizedBox(height: compact ? 14 : (short ? 14 : 26)),
          Text(
            context.tr('Spokojne rodzicielstwo po rozstaniu'),
            style: BrandText.hero.copyWith(
              color: BrandTokens.ink,
              fontSize: compact ? 28 : (short ? 32 : 36),
              fontWeight: FontWeight.w400,
              fontVariations: [
                FontVariation(
                  'opsz',
                  (compact ? 28.0 : (short ? 32.0 : 36.0)),
                ),
                const FontVariation('wght', 400),
              ],
              height: 1.05,
              letterSpacing:
                  compact ? -0.42 : (short ? -0.48 : -0.54),
            ),
          ),
          SizedBox(height: compact ? 14 : (short ? 16 : 20)),
          // Linia marki (3 px) + koralowy znacznik 22×11 — jak na kartach nagłówka.
          const SizedBox(
            height: 11,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 4,
                  child: SizedBox(
                    height: 3,
                    child: ColoredBox(color: BrandTokens.lineColor),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  child: SizedBox(
                    width: 22,
                    height: 11,
                    child: ColoredBox(color: BrandTokens.accent),
                  ),
                ),
              ],
            ),
          ),
          if (!compact) ...[
            SizedBox(height: short ? 18 : 34),
            _FeatureBullet(
              dense: short,
              icon: Icons.chat_bubble_outline,
              title: context.tr('Komunikacja'),
              subtitle: context.tr(
                'Wiadomości i archiwizacja rozmów w jednym miejscu.',
              ),
            ),
            SizedBox(height: featureGap),
            _FeatureBullet(
              dense: short,
              icon: Icons.calendar_month_outlined,
              title: context.tr('Organizacja'),
              subtitle: context.tr(
                'Kalendarz opieki, wydarzenia i zamiany terminów bez chaosu.',
              ),
            ),
            SizedBox(height: featureGap),
            _FeatureBullet(
              dense: short,
              icon: Icons.account_balance_wallet_outlined,
              title: context.tr('Finanse'),
              subtitle: context.tr(
                'Wydatki, paragony i rozliczenia zaprojektowane pod wspólne rodzicielstwo.',
              ),
            ),
          ],
          SizedBox(height: compact ? 22 : (short ? 18 : 28)),
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              compact ? 18 : 26,
              compact || short ? 16 : 26,
              compact ? 18 : 26,
              compact || short ? 14 : 24,
            ),
            decoration: BoxDecoration(
              color: BrandTokens.paper,
              borderRadius: BorderRadius.circular(BrandTokens.radius),
              border: Border.all(color: BrandTokens.olive, width: BrandTokens.lineWidth),
              boxShadow: const [],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(
                    'Tryb demo — sprawdź czy aplikacja Ci pomoże',
                  ),
                  style: _loginSans(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                    fontSize: compact ? 16 : 18,
                    height: 1.35,
                  ),
                ),
                SizedBox(height: compact ? 16 : 22),
                _DemoLaunchButton(
                  label: context.tr('Tryb demo'),
                  expanded: demoPickerOpen,
                  onPressed: onDemoHorseTap,
                ),
                if (demoPickerOpen) ...[
                  const SizedBox(height: 14),
                  Text(
                    context.tr('Wybierz tryb wersji demo'),
                    style: _loginSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _DemoRoleButton(
                    label: context.tr('Anna — matka'),
                    icon: Icons.person_outline,
                    onTap: onDemoRoleSelected == null
                        ? null
                        : () => onDemoRoleSelected!(UserRole.parentA),
                  ),
                  const SizedBox(height: 8),
                  _DemoRoleButton(
                    label: context.tr('Marek — ojciec'),
                    icon: Icons.person,
                    onTap: onDemoRoleSelected == null
                        ? null
                        : () => onDemoRoleSelected!(UserRole.parentB),
                  ),
                  const SizedBox(height: 8),
                  _DemoRoleButton(
                    label: context.tr('Zosia — dziecko'),
                    icon: Icons.child_care,
                    onTap: onDemoRoleSelected == null
                        ? null
                        : () => onDemoRoleSelected!(UserRole.child),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureBullet extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool dense;
  const _FeatureBullet({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final tile = dense ? 52.0 : 64.0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: tile,
          height: tile,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(dense ? 14 : 18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
          ),
          child: Icon(icon, color: Colors.white, size: dense ? 24 : 28),
        ),
        SizedBox(width: dense ? 14 : 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: _loginSans(
                  color: Colors.white,
                  fontSize: dense ? 20 : 24,
                  fontWeight: FontWeight.w500,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: _loginSans(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: dense ? 15 : 18,
                  fontWeight: FontWeight.w400,
                  height: 1.45,
                  letterSpacing: 0.01,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ModeSelector extends StatefulWidget {
  final _AuthMode mode;
  final ValueChanged<_AuthMode> onChanged;

  const _ModeSelector({required this.mode, required this.onChanged});

  @override
  State<_ModeSelector> createState() => _ModeSelectorState();
}

class _ModeSelectorState extends State<_ModeSelector> {
  _AuthMode? _hovered;

  @override
  Widget build(BuildContext context) {
    final items = <(_AuthMode, String)>[
      (_AuthMode.login, context.tr('Logowanie')),
      (_AuthMode.register, context.tr('Rejestracja')),
      (_AuthMode.join, context.tr('Zaproszenie')),
    ];
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return SizedBox(
      height: 44,
      child: Row(
        children: items.map((item) {
          final selected = widget.mode == item.$1;
          final hovered = _hovered == item.$1;
          return Expanded(
            child: MouseRegion(
              onEnter: (_) => setState(() => _hovered = item.$1),
              onExit: (_) => setState(() => _hovered = null),
              child: InkWell(
                onTap: () => widget.onChanged(item.$1),
                borderRadius: BorderRadius.circular(BrandTokens.radius),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: reduceMotion ? 0 : 180),
                  curve: const Cubic(0.2, 0.8, 0.2, 1),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
                  decoration: BoxDecoration(
                    color: hovered && !selected
                        ? BrandTokens.hair.withValues(alpha: 0.5)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(BrandTokens.radius),
                    border: Border(
                      bottom: BorderSide(
                        color: selected ? BrandTokens.olive : BrandTokens.hair,
                        width: selected ? 2.5 : 1,
                      ),
                    ),
                  ),
                  child: Text(
                    item.$2,
                    style: _loginSans(
                      fontSize: 15,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.w400,
                      color: selected
                          ? BrandTokens.ink
                          : BrandTokens.muted,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _RoleChoiceChip extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RoleChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_RoleChoiceChip> createState() => _RoleChoiceChipState();
}

class _RoleChoiceChipState extends State<_RoleChoiceChip> {
  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: widget.label,
      child: BrandTapSurface(
        color: selected ? BrandTokens.action : BrandTokens.paper,
        side: BorderSide(
          color: selected ? BrandTokens.action : BrandTokens.hair,
          width: BrandTokens.lineWidth,
        ),
        variant: selected
            ? BrandButtonVariant.primary
            : BrandButtonVariant.secondary,
        onTap: widget.onTap,
        child: SizedBox(
          height: 48,
          width: double.infinity,
          child: Center(
            child: Text(
              widget.label,
              style: _loginSans(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: selected ? BrandTokens.actionFg : BrandTokens.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoRoleButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  const _DemoRoleButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BrandTapSurface(
      color: BrandTokens.paper,
      side: const BorderSide(
        color: BrandTokens.olive,
        width: BrandTokens.lineWidth,
      ),
      variant: BrandButtonVariant.secondary,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: BrandTokens.action, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: _loginSans(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: BrandTokens.muted,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

// From Uiverse.io by AbanoubMagdy1 - https://uiverse.io/AbanoubMagdy1/afraid-yak-99
// MIT License, Copyright (c) AbanoubMagdy1 (Abanoub Magdy)
class _Field extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onToggleObscure;

  const _Field({
    required this.controller,
    required this.label,
    required this.hint,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.autofillHints = const <String>[],
    this.onSubmitted,
    this.onToggleObscure,
  });

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  late final FocusNode _focusNode;

  bool get _focused => _focusNode.hasFocus;

  bool get _hasValue => widget.controller.text.isNotEmpty;

  bool get _raised => _focused || _hasValue;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_onFieldChanged);
    widget.controller.addListener(_onFieldChanged);
  }

  @override
  void didUpdateWidget(_Field oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onFieldChanged);
      widget.controller.addListener(_onFieldChanged);
    }
  }

  void _onFieldChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onFieldChanged);
    _focusNode.removeListener(_onFieldChanged);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final chars = widget.label.characters.toList(growable: false);
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                obscureText: widget.obscureText,
                keyboardType: widget.keyboardType,
                textInputAction: widget.textInputAction,
                autofillHints: widget.autofillHints,
                onSubmitted: widget.onSubmitted,
                autocorrect: false,
                enableSuggestions: false,
                cursorColor: BrandTokens.brand,
                style: _loginSans(
                  fontSize: 16,
                  height: 1.2,
                  fontWeight: FontWeight.w400,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  labelText: widget.label,
                  labelStyle: const TextStyle(
                    fontSize: 0,
                    height: 0,
                    color: Colors.transparent,
                  ),
                  hintText: _focused && !_hasValue ? widget.hint : null,
                  hintStyle: _loginSans(
                    fontSize: 16,
                    height: 1.2,
                    fontWeight: FontWeight.w400,
                    color: BrandTokens.muted,
                  ),
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  contentPadding: EdgeInsets.fromLTRB(
                    5,
                    10,
                    widget.onToggleObscure == null ? 5 : 48,
                    10,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  suffixIcon: widget.onToggleObscure == null
                      ? null
                      : IconButton(
                          tooltip: widget.obscureText
                              ? context.tr('Pokaż hasło')
                              : context.tr('Ukryj hasło'),
                          onPressed: widget.onToggleObscure,
                          icon: Icon(
                            widget.obscureText
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 22,
                            color: BrandTokens.muted,
                          ),
                        ),
                ),
              ),
              Positioned(
                left: 5,
                top: 10,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < chars.length; i++)
                          _WaveLabelChar(
                            char: chars[i],
                            index: i,
                            raised: _raised,
                            reduceMotion: reduceMotion,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              const SizedBox(
                width: double.infinity,
                child: ColoredBox(
                  color: BrandTokens.muted,
                  child: SizedBox(height: 1),
                ),
              ),
              _WaveBar(focused: _focused, reduceMotion: reduceMotion),
            ],
          ),
        ],
      ),
    );
  }
}

class _WaveLabelChar extends StatefulWidget {
  final String char;
  final int index;
  final bool raised;
  final bool reduceMotion;

  const _WaveLabelChar({
    required this.char,
    required this.index,
    required this.raised,
    required this.reduceMotion,
  });

  @override
  State<_WaveLabelChar> createState() => _WaveLabelCharState();
}

class _WaveLabelCharState extends State<_WaveLabelChar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _t;
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 200),
    );
    _t = CurvedAnimation(parent: _controller, curve: Curves.ease);
    if (widget.raised) {
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(_WaveLabelChar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion != oldWidget.reduceMotion) {
      _controller.duration = widget.reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 200);
    }
    if (widget.raised == oldWidget.raised &&
        widget.index == oldWidget.index &&
        widget.reduceMotion == oldWidget.reduceMotion) {
      return;
    }
    if (widget.reduceMotion) {
      _delay?.cancel();
      _controller.value = widget.raised ? 1 : 0;
      return;
    }
    _delay?.cancel();
    _delay = Timer(Duration(milliseconds: widget.index * 50), () {
      if (!mounted) {
        return;
      }
      if (widget.raised) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      builder: (context, child) {
        final raised = _t.value;
        return Transform.translate(
          offset: Offset(0, -20 * raised),
          child: Text(
            widget.char,
            style: _loginSans(
              fontSize: 18 - 4 * raised,
              fontWeight: FontWeight.w400,
              color: Color.lerp(BrandTokens.muted, BrandTokens.brand, raised),
            ),
          ),
        );
      },
    );
  }
}

class _WaveBar extends StatelessWidget {
  final bool focused;
  final bool reduceMotion;

  const _WaveBar({required this.focused, required this.reduceMotion});

  @override
  Widget build(BuildContext context) {
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 200);
    return SizedBox(
      height: 2,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final half = focused ? constraints.maxWidth / 2 : 0.0;
          return Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: AnimatedContainer(
                    duration: duration,
                    curve: Curves.ease,
                    height: 2,
                    width: half,
                    color: BrandTokens.brand,
                  ),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AnimatedContainer(
                    duration: duration,
                    curve: Curves.ease,
                    height: 2,
                    width: half,
                    color: BrandTokens.brand,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StartLanguageButton extends StatefulWidget {
  final String languageCode;
  final VoidCallback onPick;

  const _StartLanguageButton({
    required this.languageCode,
    required this.onPick,
  });

  @override
  State<_StartLanguageButton> createState() => _StartLanguageButtonState();
}

class _StartLanguageButtonState extends State<_StartLanguageButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: Duration(milliseconds: reduceMotion ? 0 : 150),
        curve: const Cubic(0.2, 0.8, 0.2, 1),
        transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
        transformAlignment: Alignment.center,
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: BrandTokens.paper,
          borderRadius: BorderRadius.circular(BrandTokens.radius),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPick,
            borderRadius: BorderRadius.circular(BrandTokens.radius),
            child: Tooltip(
              message: widget.languageCode == 'en' ? 'English' : 'Polski',
              child: Center(
                child: LanguageFlag(
                  languageCode: widget.languageCode,
                  size: 28,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginPrimaryButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  const _LoginPrimaryButton({required this.onPressed, required this.child});

  @override
  Widget build(BuildContext context) {
    final height = BrandTokens.tap > 52 ? BrandTokens.tap : 52.0;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: BrandButtonStyles.surface(
          context,
          background: BrandTokens.action,
          foreground: BrandTokens.actionFg,
          variant: BrandButtonVariant.primary,
          padding: const EdgeInsets.symmetric(vertical: 12),
          minimumSize: Size(double.infinity, height),
          textStyle: BrandText.button.copyWith(fontSize: 16),
        ),
        child: child,
      ),
    );
  }
}

class _DemoLaunchButton extends StatelessWidget {
  final String label;
  final bool expanded;
  final VoidCallback? onPressed;
  const _DemoLaunchButton({
    required this.label,
    required this.expanded,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(
          expanded ? Icons.expand_less : Icons.play_arrow_rounded,
          color: enabled ? BrandTokens.ink : BrandTokens.muted,
          size: 22,
        ),
        label: Text(label),
        style: BrandButtonStyles.surface(
          context,
          background: enabled ? BrandTokens.highlight : BrandTokens.card,
          foreground: enabled ? BrandTokens.ink : BrandTokens.muted,
          side: BorderSide(
            color: enabled ? BrandTokens.error : BrandTokens.hair,
            width: BrandTokens.lineWidth,
          ),
          // Peach fill — same matte clay bevel as primary actions.
          variant: BrandButtonVariant.primary,
          padding: EdgeInsets.zero,
          minimumSize: const Size(double.infinity, 48),
          textStyle: BrandText.button,
        ),
      ),
    );
  }
}

class _ForgotPasswordDialog extends StatefulWidget {
  final String initialEmail;
  final Future<bool> Function(String email) onSubmit;
  final String? Function(BuildContext context) authErrorOf;

  const _ForgotPasswordDialog({
    required this.initialEmail,
    required this.onSubmit,
    required this.authErrorOf,
  });

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  late final TextEditingController _emailController;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _emailController.text.trim();
    // Root messenger — dialog context + keyboard can assert on floating bars.
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (email.isEmpty || !email.contains('@')) {
      messenger?.showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Podaj prawidłowy adres e-mail.')),
        ),
      );
      return;
    }

    setState(() => _sending = true);
    final ok = await widget.onSubmit(email);
    if (!mounted) {
      return;
    }
    setState(() => _sending = false);

    if (ok) {
      Navigator.pop(context, email);
      return;
    }

    final err = widget.authErrorOf(context) ??
        context.tr('Nie udało się wysłać hasła.');
    messenger?.showTopSnackBar(
      SnackBar(
        content: Text(err),
        backgroundColor: AppTheme.errorColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr('Nie pamiętam hasła')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr(
              'Podaj e-mail konta. Wyślemy link do ustawienia nowego hasła. Sprawdź skrzynkę i kliknij w link.',
            ),
            style: _loginSans(
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autofocus: true,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) {
              if (!_sending) {
                _send();
              }
            },
            decoration: InputDecoration(
              labelText: context.tr('E-mail'),
              hintText: 'twoj@email.pl',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.pop(context),
          child: Text(context.tr('Anuluj')),
        ),
        ElevatedButton(
          onPressed: _sending ? null : _send,
          style: ElevatedButton.styleFrom(
            backgroundColor: BrandTokens.action,
            foregroundColor: Colors.white,
          ),
          child: _sending
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(context.tr('Wyślij link')),
        ),
      ],
    );
  }
}

/// Text-only — no frame — with a clearly visible light ripple on press.
class _ForgotPasswordButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;

  const _ForgotPasswordButton({
    required this.onPressed,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    // Avoid BrandButtonStyles.polish here: it sets NoSplash + animationDuration 0,
    // which makes the wave invisible.
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        splashFactory: InkRipple.splashFactory,
        splashColor: BrandTokens.brand.withValues(alpha: 0.28),
        highlightColor: BrandTokens.brand.withValues(alpha: 0.14),
        hoverColor: BrandTokens.brand.withValues(alpha: 0.08),
        radius: 56,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: BrandTokens.tap,
            minHeight: BrandTokens.tap,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Text(
              label,
              style: BrandText.button.copyWith(
                fontSize: 15,
                color: enabled ? BrandTokens.brand : BrandTokens.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
