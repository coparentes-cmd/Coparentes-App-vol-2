import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../config/legal_config.dart';
import '../../../models/models.dart';
import '../../../providers/app_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/brand_tokens.dart';
import '../../../utils/client_platform.dart';
import '../../../widgets/mobile_onboarding_chrome.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';

/// Mobile-only home card while only one adult is in the workspace.
class PartnerPendingBanner extends StatefulWidget {
  const PartnerPendingBanner({super.key});

  @override
  State<PartnerPendingBanner> createState() => _PartnerPendingBannerState();
}

class _PartnerPendingBannerState extends State<PartnerPendingBanner> {
  bool _collapsed = false;
  bool _loaded = false;

  static String _prefsKey(String workspaceId) =>
      'partner_invite_banner_collapsed_$workspaceId';

  Future<void> _load(String workspaceId) async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _collapsed = prefs.getBool(_prefsKey(workspaceId)) ?? false;
      _loaded = true;
    });
  }

  Future<void> _setCollapsed(String workspaceId, bool value) async {
    setState(() => _collapsed = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsKey(workspaceId), value);
  }

  int _adultCount(Workspace? ws) {
    if (ws == null) return 0;
    return ws.members
        .where(
          (m) => m.role == UserRole.parentA || m.role == UserRole.parentB,
        )
        .length;
  }

  String _shareBody(String code) {
    return 'Zapraszam Cię do Coparentes, żebyśmy mieli wspólny kalendarz i czat '
        'w sprawach dziecka. Kod: $code. W aplikacji lub w przeglądarce na '
        '${LegalConfig.websiteUrl.replaceFirst(RegExp(r'^https?://'), '')} '
        'wybierz „Dołączanie”, a potem „Dorosły”.';
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || !isMobileClientPlatform) {
      return const SizedBox.shrink();
    }

    final ap = context.watch<AppProvider>();
    final user = ap.currentUser;
    final ws = ap.currentWorkspace;
    if (user == null ||
        ws == null ||
        (user.role != UserRole.parentA && user.role != UserRole.parentB)) {
      return const SizedBox.shrink();
    }
    if (_adultCount(ws) != 1) {
      return const SizedBox.shrink();
    }

    final code = ws.inviteCode;
    final childName = ws.children.isNotEmpty ? ws.children.first.name : null;
    if (!_loaded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _load(ws.id);
      });
      return const SizedBox.shrink();
    }

    if (_collapsed) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Material(
          color: BrandTokens.parentASoft,
          borderRadius: BrandTokens.buttonBorderRadius,
          child: InkWell(
            borderRadius: BrandTokens.buttonBorderRadius,
            onTap: () => _setCollapsed(ws.id, false),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: BrandTokens.tap),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr('Zaproś drugiego rodzica'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: BrandTokens.parentA,
                        ),
                      ),
                    ),
                    const Icon(Icons.expand_more, color: BrandTokens.parentA),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Material(
        color: BrandTokens.paper,
        elevation: 0,
        borderRadius: BrandTokens.buttonBorderRadius,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BrandTokens.buttonBorderRadius,
            border: const Border.fromBorderSide(BrandTokens.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('Drugi rodzic jeszcze nie dołączył!'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: BrandTokens.olive,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _setCollapsed(ws.id, true),
                    style: TextButton.styleFrom(
                      foregroundColor: BrandTokens.action,
                      shape: RoundedRectangleBorder(
                        borderRadius: BrandTokens.nestedButtonBorderRadius(
                          outerRadius: BrandTokens.radiusButton,
                          border: BrandTokens.lineWidth,
                          padding: 16,
                        ),
                      ),
                    ),
                    child: Text(context.tr('Zwiń')),
                  ),
                ],
              ),
              if (code != null && code.isNotEmpty) ...[
                const SizedBox(height: 8),
                OnboardingDashedCodeBox(code: code),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: code));
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showTopSnackBar(
                            SnackBar(
                              content: Text(context.tr('Skopiowano')),
                            ),
                          );
                        },
                        style: MobileOnboarding.outlineButton().copyWith(
                          shape: WidgetStatePropertyAll(
                            RoundedRectangleBorder(
                              borderRadius:
                                  BrandTokens.nestedButtonBorderRadius(
                                outerRadius: BrandTokens.radiusButton,
                                border: BrandTokens.lineWidth,
                                padding: 16,
                              ),
                            ),
                          ),
                        ),
                        child: Text(context.tr('Kopiuj')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final bodyText = _shareBody(code);
                          await Clipboard.setData(
                            ClipboardData(text: bodyText),
                          );
                          final subject =
                              Uri.encodeComponent('Zaproszenie do Coparentes');
                          final body = Uri.encodeComponent(bodyText);
                          final uri = Uri.parse(
                            'mailto:?subject=$subject&body=$body',
                          );
                          unawaited(
                            launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            )
                                .timeout(
                                  const Duration(seconds: 2),
                                  onTimeout: () => false,
                                )
                                .catchError((_) => false),
                          );
                        },
                        style: MobileOnboarding.primaryButton().copyWith(
                          shape: WidgetStatePropertyAll(
                            RoundedRectangleBorder(
                              borderRadius:
                                  BrandTokens.nestedButtonBorderRadius(
                                outerRadius: BrandTokens.radiusButton,
                                border: BrandTokens.lineWidth,
                                padding: 16,
                              ),
                            ),
                          ),
                        ),
                        child: Text(context.tr('Wyślij')),
                      ),
                    ),
                  ],
                ),
              ],
              if (childName != null) ...[
                const SizedBox(height: 10),
                Text(
                  childName,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
