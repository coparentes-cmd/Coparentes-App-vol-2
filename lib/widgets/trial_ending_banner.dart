import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../screens/auth/paywall_screen.dart';
import '../theme/brand_text.dart';
import '../theme/brand_tokens.dart';
import '../utils/client_platform.dart';
import '../utils/open_url.dart';

/// In-app D−3 notice when mobile trial ends within 3 days (mockup 10).
class TrialEndingBanner extends StatefulWidget {
  const TrialEndingBanner({super.key});

  static bool shouldShow(AppUser? user) {
    if (kIsWeb || !isMobileClientPlatform) {
      return false;
    }
    if (user == null || user.role == UserRole.child) {
      return false;
    }
    return user.isTrialEndingSoon;
  }

  static int daysRemaining(AppUser user) {
    final ends = user.trialEndsAt;
    if (ends == null) {
      return 0;
    }
    final diff = ends.difference(DateTime.now());
    if (diff.isNegative) {
      return 0;
    }
    return diff.inDays;
  }

  @override
  State<TrialEndingBanner> createState() => _TrialEndingBannerState();
}

class _TrialEndingBannerState extends State<TrialEndingBanner> {
  bool _dismissed = false;
  bool _loading = false;

  String _formatEndDate(DateTime d) {
    const months = <String>[
      'stycznia',
      'lutego',
      'marca',
      'kwietnia',
      'maja',
      'czerwca',
      'lipca',
      'sierpnia',
      'września',
      'października',
      'listopada',
      'grudnia',
    ];
    return '${d.day} ${months[d.month - 1]}';
  }

  Future<void> _order() async {
    setState(() => _loading = true);
    final ap = context.read<AppProvider>();
    final url = await ap.createCheckoutUrl();
    if (!mounted) return;
    setState(() => _loading = false);
    if (url != null) {
      openExternalUrl(url);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const PaywallScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final user = app.currentUser;
    if (_dismissed || app.isDemoMode || !TrialEndingBanner.shouldShow(user)) {
      return const SizedBox.shrink();
    }

    final ends = user!.trialEndsAt!;
    final title = context
        .tr('Okres próbny kończy się {date}')
        .replaceAll('{date}', _formatEndDate(ends));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Material(
        color: BrandTokens.bg,
        shape: RoundedRectangleBorder(
          borderRadius: BrandTokens.buttonBorderRadius,
          side: const BorderSide(
            color: BrandTokens.warn,
            width: BrandTokens.lineWidth,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: BrandTokens.warn,
                    size: 22,
                  ),
                  const SizedBox(width: BrandTokens.space8),
                  Expanded(
                    child: Text(
                      title,
                      style: BrandText.bodyStrong.copyWith(
                        color: BrandTokens.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: context.tr('Zamknij'),
                    onPressed: () => setState(() => _dismissed = true),
                    icon: const Icon(Icons.close, size: 18),
                    color: BrandTokens.muted,
                    constraints: const BoxConstraints.tightFor(
                      width: BrandTokens.tap,
                      height: BrandTokens.tap,
                    ),
                    style: IconButton.styleFrom(
                      minimumSize: const Size(BrandTokens.tap, BrandTokens.tap),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.standard,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: BrandTokens.space8),
              Wrap(
                spacing: BrandTokens.space8,
                runSpacing: BrandTokens.space8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _loading ? null : _order,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BrandTokens.warn,
                      foregroundColor: BrandTokens.onBrand,
                      elevation: 0,
                      minimumSize: const Size(96, BrandTokens.tap),
                      shape: RoundedRectangleBorder(
                        borderRadius: BrandTokens.nestedButtonBorderRadius(
                          outerRadius: BrandTokens.radiusButton,
                          border: BrandTokens.lineWidth,
                          padding: 10,
                        ),
                      ),
                      textStyle: BrandText.button,
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: BrandTokens.onBrand,
                            ),
                          )
                        : Text(context.tr('Zamów')),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PaywallScreen(),
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: BrandTokens.warn,
                      minimumSize: const Size(BrandTokens.tap, BrandTokens.tap),
                      shape: RoundedRectangleBorder(
                        borderRadius: BrandTokens.nestedButtonBorderRadius(
                          outerRadius: BrandTokens.radiusButton,
                          border: BrandTokens.lineWidth,
                          padding: 10,
                        ),
                      ),
                    ),
                    child: Text(
                      context.tr('Zobacz szczegóły'),
                      style: BrandText.bodyStrong.copyWith(
                        color: BrandTokens.warn,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
