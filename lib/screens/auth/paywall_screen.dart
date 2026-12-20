import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/legal_config.dart';
import '../../l10n/app_strings.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../theme/brand_text.dart';
import '../../theme/brand_tokens.dart';
import '../../utils/app_snackbar.dart';
import '../../utils/open_url.dart';
import '../../widgets/brand_widgets.dart';
import '../../widgets/mobile_onboarding_chrome.dart';
import 'subscription_screen.dart';

/// Mobile-only gate when trial/subscription is missing (F3) — mockup 11.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _checkoutLoading = false;
  bool _portalLoading = false;

  bool get _busy => _checkoutLoading || _portalLoading;

  Future<void> _startCheckout() async {
    setState(() => _checkoutLoading = true);
    final ap = context.read<AppProvider>();
    final url = await ap.createCheckoutUrl();
    if (!mounted) {
      return;
    }
    setState(() => _checkoutLoading = false);

    if (url == null) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            ap.authError ?? context.tr('Nie udało się otworzyć płatności.'),
          ),
          backgroundColor: BrandTokens.error,
        ),
      );
      return;
    }

    openExternalUrl(url);
  }

  Future<void> _openPortal() async {
    setState(() => _portalLoading = true);
    final ap = context.read<AppProvider>();
    final url = await ap.createPortalUrl();
    if (!mounted) {
      return;
    }
    setState(() => _portalLoading = false);

    if (url == null) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            ap.authError ??
                context.tr('Nie udało się otworzyć portalu subskrypcji.'),
          ),
          backgroundColor: BrandTokens.error,
        ),
      );
      return;
    }

    openExternalUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppProvider>().currentUser;
    final status = user?.billingStatus ?? BillingStatus.none;
    final hasStripeCustomer = user?.billingSource == 'stripe';
    final isActive = status == BillingStatus.active;

    if (isActive) {
      return const SubscriptionScreen();
    }

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: BrandTokens.bg,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const BrandLogo(width: 160, height: 44),
                        const Spacer(),
                        Text(
                          context.tr('Twój okres próbny się skończył!'),
                          textAlign: TextAlign.center,
                          style: BrandText.l.copyWith(color: BrandTokens.ink),
                        ),
                        const SizedBox(height: BrandTokens.space12),
                        Text(
                          context.tr('29,99 zł miesięcznie, zawiera VAT'),
                          textAlign: TextAlign.center,
                          style: BrandText.m.copyWith(color: BrandTokens.muted),
                        ),
                        const SizedBox(height: BrandTokens.space24),
                        OnboardingInfoBox(
                          text: context.tr(
                            'Aplikacja webowa Coparentes pozostaje bez płatności. '
                            'Na telefonie subskrypcja odblokowuje pełny dostęp.',
                          ),
                        ),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: _busy ? null : _startCheckout,
                          style: MobileOnboarding.primaryButton(enabled: !_busy),
                          child: _checkoutLoading
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: BrandTokens.onBrand,
                                  ),
                                )
                              : Text(
                                  context.tr('Zamawiam i płacę'),
                                  style: BrandText.button.copyWith(
                                    color: BrandTokens.onBrand,
                                  ),
                                ),
                        ),
                        if (hasStripeCustomer) ...[
                          const SizedBox(height: BrandTokens.space8),
                          OutlinedButton(
                            onPressed: _busy ? null : _openPortal,
                            style: MobileOnboarding.outlineButton(),
                            child: _portalLoading
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: BrandTokens.brand,
                                    ),
                                  )
                                : Text(
                                    context.tr('Zarządzaj subskrypcją'),
                                    style: BrandText.button.copyWith(
                                      color: BrandTokens.ink,
                                    ),
                                  ),
                          ),
                        ],
                        const SizedBox(height: BrandTokens.space8),
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => openExternalUrl(LegalConfig.websiteUrl),
                          style: TextButton.styleFrom(
                            foregroundColor: BrandTokens.brand,
                            minimumSize:
                                const Size(BrandTokens.tap, BrandTokens.tap),
                            shape: RoundedRectangleBorder(
                              borderRadius: BrandTokens.buttonBorderRadius,
                            ),
                          ),
                          child: Text(
                            context.tr(
                              'Korzystaj dalej w przeglądarce za darmo',
                            ),
                            textAlign: TextAlign.center,
                            style: BrandText.bodyStrong.copyWith(
                              color: BrandTokens.brand,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => context.read<AppProvider>().logout(),
                          style: TextButton.styleFrom(
                            foregroundColor: BrandTokens.error,
                            minimumSize:
                                const Size(BrandTokens.tap, BrandTokens.tap),
                            shape: RoundedRectangleBorder(
                              borderRadius: BrandTokens.buttonBorderRadius,
                            ),
                          ),
                          child: Text(
                            context.tr('Wyloguj'),
                            style: BrandText.button.copyWith(
                              color: BrandTokens.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
