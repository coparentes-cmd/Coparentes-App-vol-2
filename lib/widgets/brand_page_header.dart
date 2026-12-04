import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/brand_text.dart';
import '../theme/brand_tokens.dart';
import 'brand_button.dart';
import 'brand_widgets.dart';

/// Odstęp między paskiem statusu a kartą nagłówka (Czat, Kalendarz).
const double kBrandPageHeaderTopGap = BrandTokens.space16;

/// Wysokość karty [BrandPageHeader]: treść skalowana z tekstem, ale nie mniej
/// niż wspólne [kBrandHeaderBodyHeight] (koniec karty jak na Start).
double brandPageHeaderHeight(
  BuildContext context, {
  required bool hasBack,
  required bool hasEyebrow,
  required bool hasMeta,
  bool hasActionAboveRule = false,
  bool hasActionBelowRule = false,
}) {
  final scaler = MediaQuery.textScalerOf(context);
  final belowRule = hasActionBelowRule
      ? 8 + BrandTokens.tap
      : (hasMeta ? 12 + scaler.scale(15) * 1.4 : 0);
  final content = 12 +
      (hasBack ? BrandTokens.tap : 0) +
      (hasEyebrow ? scaler.scale(12) * 1.3 + 8 : 0) +
      scaler.scale(44) +
      (hasActionAboveRule ? 8 + BrandTokens.tap + 6 : 20) +
      11 +
      belowRule +
      20;
  const minCard = kBrandHeaderBodyHeight - kBrandPageHeaderTopGap;
  return content < minCard ? minCard : content;
}

/// Brzoskwiniowa karta nagłówka zakładki: ← / eyebrow / tytuł Newsreader /
/// linia 3 px z koralowym znacznikiem 22×11 / meta.
///
/// Opcjonalnie [actionAboveRule] / [actionBelowRule] — akcje po prawej,
/// tuż nad / pod zieloną linią marki (np. Szukaj / Nowy wątek na Czacie).
class BrandPageHeader extends StatelessWidget {
  final String title;
  final String eyebrow;
  final String? meta;
  final VoidCallback? onBack;
  final Widget? actionAboveRule;
  final Widget? actionBelowRule;

  const BrandPageHeader({
    super.key,
    required this.title,
    this.eyebrow = '',
    this.meta,
    this.onBack,
    this.actionAboveRule,
    this.actionBelowRule,
  });

  @override
  Widget build(BuildContext context) {
    final metaText = meta;
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            if (onBack != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Semantics(
                    button: true,
                    label: context.tr('Wróć'),
                    child: InkWell(
                      onTap: onBack,
                      child: const SizedBox(
                        width: BrandTokens.tap,
                        height: BrandTokens.tap,
                        child: Center(
                          child: Text(
                            '←',
                            style: TextStyle(
                              fontSize: 22,
                              color: BrandTokens.ink,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (eyebrow.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  eyebrow,
                  style: BrandText.xs.copyWith(
                    color: BrandTokens.ink,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                title,
                style: BrandText.hero.copyWith(
                  color: BrandTokens.ink,
                  fontSize: 44,
                  fontWeight: FontWeight.w400,
                  fontVariations: const [
                    FontVariation('opsz', 44),
                    FontVariation('wght', 400),
                  ],
                  height: 1.0,
                  letterSpacing: -0.88,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (actionAboveRule != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12, bottom: 6),
                  child: actionAboveRule,
                ),
              ),
            ] else
              const SizedBox(height: 20),
            // Linia marki (3 px) z koralowym znacznikiem 22×11 na lewym końcu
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
            if (metaText != null || actionBelowRule != null) ...[
              SizedBox(height: actionBelowRule != null ? 8 : 12),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: actionBelowRule != null ? 12 : 16,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (metaText != null)
                      Expanded(
                        child: Text(
                          metaText,
                          style: BrandText.s.copyWith(color: BrandTokens.muted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      )
                    else
                      const Spacer(),
                    if (actionBelowRule != null) actionBelowRule!,
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Kwadratowy przycisk akcji pod nagłówkiem (np. „+ Dodaj”): wypełniony
/// kolorem marki albo z obrysem.
class BrandActionButton extends StatelessWidget {
  final String label;
  final bool leadingPlus;
  final bool filled;
  final VoidCallback onPressed;

  const BrandActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = true,
    this.leadingPlus = false,
  });

  @override
  Widget build(BuildContext context) {
    return BrandButton(
      label: label,
      onPressed: onPressed,
      leadingPlus: leadingPlus,
      variant:
          filled ? BrandButtonVariant.primary : BrandButtonVariant.secondary,
    );
  }
}
