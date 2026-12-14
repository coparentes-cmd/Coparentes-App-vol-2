import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/brand_text.dart';
import '../theme/brand_tokens.dart';
import 'brand_button.dart';
import 'brand_expand_add_button.dart';
import 'brand_widgets.dart';

/// Odstęp między paskiem statusu a kartą nagłówka (Czat, Kalendarz, …).
const double kBrandPageHeaderTopGap = BrandTokens.space16;

/// Blok linii marki: 3 px `#115A51` + koralowy znacznik 22×11 (bez zmian).
const double kBrandHeaderLineBlockHeight = 11;

/// Odstęp tytuł → linia (Start + podstrony).
const double kBrandHeaderTitleToLineGap = 8;

/// Start: odstępy pod linią.
const double kBrandHeaderLineToMetaGap = 8;
const double kBrandHeaderBottomPad = 16;

/// Podstrony: ciaśniejszy blok pod zieloną kreską.
const double kBrandTabHeaderLineToMetaGap = 4;
const double kBrandTabHeaderBottomPad = 8;

/// Tytuł zakładki (Newsreader).
const double kBrandTabHeaderTitleSize = 28;
const double kBrandTabHeaderTitleLineHeight = 34;

/// Meta pod linią.
const double kBrandTabHeaderMetaSize = 14;
const double kBrandTabHeaderMetaLineHeight = 20;

/// Komunikat na Start (Newsreader), max 2 linie przy skali 1.0.
const double kBrandStartHeroSize = 30;
const double kBrandStartHeroLineHeight = 36;

/// Wysokość karty [BrandPageHeader]: treść × skala, nie mniej niż
/// [kBrandTabHeaderMinHeight].
///
/// Eyebrow nie jest renderowany ani wliczany. Slot pod linią zawsze jak na
/// Czacie (równe karty także bez tekstu mety).
double brandPageHeaderHeight(
  BuildContext context, {
  required bool hasBack,
  required bool hasEyebrow,
  required bool hasMeta,
  bool hasActionAboveRule = false,
  bool hasActionBelowRule = false,
}) {
  final _ = (hasEyebrow, hasMeta);
  final scaler = MediaQuery.textScalerOf(context);
  // Akcje to zwykle BrandExpandAddButton (średnica 48).
  const actionH = BrandExpandAddButton.diameter;
  // Lupa siedzi w rzędzie z tytułem (max title/action), nie jako osobny blok
  // nad linią — dzięki temu brzoskwinia ≈ Kalendarz.
  final titleBlock = hasActionAboveRule
      ? (scaler.scale(kBrandTabHeaderTitleLineHeight) < actionH
          ? actionH
          : scaler.scale(kBrandTabHeaderTitleLineHeight))
      : scaler.scale(kBrandTabHeaderTitleLineHeight);
  final belowGap = hasActionBelowRule
      ? kBrandTabHeaderLineToMetaGap + actionH
      : kBrandTabHeaderLineToMetaGap +
          scaler.scale(kBrandTabHeaderMetaLineHeight);
  final content = (hasBack ? BrandTokens.tap : 0) +
      titleBlock +
      kBrandHeaderTitleToLineGap +
      kBrandHeaderLineBlockHeight +
      belowGap +
      kBrandTabHeaderBottomPad;
  return content < kBrandTabHeaderMinHeight
      ? kBrandTabHeaderMinHeight
      : content;
}

/// Brzoskwiniowa karta nagłówka zakładki: opcjonalne ← / tytuł Newsreader /
/// linia 3 px z koralowym znacznikiem 22×11 / meta.
///
/// Eyebrow („RODZINA …”) nie jest renderowany.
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
    final metaLineHeight =
        MediaQuery.textScalerOf(context).scale(kBrandTabHeaderMetaLineHeight);
    return Align(
      alignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: BrandText.hero.copyWith(
                      color: BrandTokens.ink,
                      fontSize: kBrandTabHeaderTitleSize,
                      fontWeight: FontWeight.w400,
                      fontVariations: const [
                        FontVariation('opsz', kBrandTabHeaderTitleSize),
                        FontVariation('wght', 400),
                      ],
                      height: kBrandTabHeaderTitleLineHeight /
                          kBrandTabHeaderTitleSize,
                      letterSpacing: -0.56,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (actionAboveRule != null) ...[
                  const SizedBox(width: 8),
                  actionAboveRule!,
                ],
              ],
            ),
          ),
          const SizedBox(height: kBrandHeaderTitleToLineGap),
          // Linia marki (3 px) z koralowym znacznikiem 22×11 — bez zmian.
          const SizedBox(
            height: kBrandHeaderLineBlockHeight,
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
          const SizedBox(height: kBrandTabHeaderLineToMetaGap),
          Padding(
            padding: EdgeInsets.fromLTRB(
              actionBelowRule != null ? 12 : 16,
              0,
              actionBelowRule != null ? 12 : 16,
              kBrandTabHeaderBottomPad,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (metaText != null)
                  Expanded(
                    child: Text(
                      metaText,
                      style: BrandText.s.copyWith(
                        color: BrandTokens.muted,
                        fontSize: kBrandTabHeaderMetaSize,
                        height: kBrandTabHeaderMetaLineHeight /
                            kBrandTabHeaderMetaSize,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                else
                  Expanded(child: SizedBox(height: metaLineHeight)),
                if (actionBelowRule != null) actionBelowRule!,
              ],
            ),
          ),
        ],
      ),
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
