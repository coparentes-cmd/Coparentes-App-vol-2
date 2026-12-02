import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_strings.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../theme/brand_text.dart';
import '../../theme/brand_tokens.dart';
import '../../utils/app_snackbar.dart';
import '../../utils/open_url.dart';
import '../../widgets/mobile_onboarding_chrome.dart';

/// Mobile subscription status (mockup 12).
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  bool _loading = false;

  String _formatDate(DateTime? d) {
    if (d == null) return '—';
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

  Future<void> _openPortal() async {
    setState(() => _loading = true);
    final ap = context.read<AppProvider>();
    final url = await ap.createPortalUrl();
    if (!mounted) return;
    setState(() => _loading = false);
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
    final active = status == BillingStatus.active;
    final nextPay = user?.currentPeriodEnd ?? user?.trialEndsAt;

    return Scaffold(
      backgroundColor: BrandTokens.bg,
      appBar: AppBar(
        title: Text(
          context.tr('Subskrypcja'),
          style: BrandText.m.copyWith(color: BrandTokens.ink),
        ),
        backgroundColor: BrandTokens.bg,
        foregroundColor: BrandTokens.ink,
        elevation: 0,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: BrandTokens.paper,
                          borderRadius:
                              BorderRadius.circular(BrandTokens.radius),
                          border: Border.all(
                            color: BrandTokens.hair,
                            width: BrandTokens.hairlineWidth,
                          ),
                        ),
                        child: Column(
                          children: [
                            _Row(
                              label: context.tr('Status'),
                              value: active
                                  ? context.tr('Aktywna')
                                  : context.tr(status.name),
                              valueColor: active
                                  ? BrandTokens.success
                                  : BrandTokens.ink,
                            ),
                            const Divider(height: 24),
                            _Row(
                              label: context.tr('Plan'),
                              value: context.tr('29,99 zł / miesiąc'),
                            ),
                            const Divider(height: 24),
                            _Row(
                              label: context.tr('Następna płatność'),
                              value: _formatDate(nextPay),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: BrandTokens.space12),
                      Text(
                        context.tr(
                          'Potwierdzenia płatności wysyłamy e-mailem. '
                          'Subskrypcją zarządzasz w Stripe (anulowanie, karta).',
                        ),
                        style: BrandText.s.copyWith(color: BrandTokens.muted),
                      ),
                      const Spacer(),
                      OutlinedButton(
                        onPressed: _loading ? null : _openPortal,
                        style: MobileOnboarding.outlineButton(),
                        child: _loading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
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
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _Row({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: BrandText.s.copyWith(
              color: BrandTokens.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: BrandTokens.space8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: BrandText.s.copyWith(
              fontWeight: FontWeight.w700,
              color: valueColor ?? BrandTokens.ink,
            ),
          ),
        ),
      ],
    );
  }
}
