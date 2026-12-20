import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/brand_text.dart';
import '../theme/brand_tokens.dart';
import 'brand_button.dart';
import 'brand_expand_add_button.dart';
import 'brand_segmented_control.dart';
import 'brand_widgets.dart';

/// Odstęp między paskiem statusu a belką nagłówka (Czat, Kalendarz, …).
const double kBrandPageHeaderTopGap = BrandTokens.space8;

/// Blok linii marki pod belką: koralowy 22×11 + linia 3 px (jak Start).
const double kBrandHeaderLineBlockHeight = 11;

/// Odstęp tytuł → linia (Start + podstrony).
const double kBrandHeaderTitleToLineGap = 0;

/// Start: odstępy pod linią.
const double kBrandHeaderLineToMetaGap = 8;
const double kBrandHeaderBottomPad = 16;

/// Podstrony: ciaśniejszy blok pod kreską.
const double kBrandTabHeaderLineToMetaGap = 4;
const double kBrandTabHeaderBottomPad = 8;

/// Tytuł zakładki (Newsreader) — tylko dla czytnika; belka wizualna bez nazwy.
const double kBrandTabHeaderTitleSize = 28;
const double kBrandTabHeaderTitleLineHeight = 34;

/// Meta pod linią.
const double kBrandTabHeaderMetaSize = 14;
const double kBrandTabHeaderMetaLineHeight = 20;

/// Komunikat na Start (Newsreader), max 2 linie przy skali 1.0 (v7: 28).
const double kBrandStartHeroSize = 28;
const double kBrandStartHeroLineHeight = 28 * 1.15;

/// Wysokość belki z ← + logo (± akcja).
const double kBrandTabHeaderBarHeight = 52;

/// Logo w belce zakładki (v7: 34).
const double kBrandTabHeaderLogoSize = 34;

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
  final _ = (hasEyebrow, hasMeta, hasBack);
  final scaler = MediaQuery.textScalerOf(context);
  const actionH = BrandExpandAddButton.diameter;
  final barH = hasActionAboveRule
      ? (kBrandTabHeaderBarHeight < actionH ? actionH : kBrandTabHeaderBarHeight)
      : kBrandTabHeaderBarHeight;
  final segmentH = brandSegmentHeightFor(context);
  final belowActionH = actionH > segmentH ? actionH : segmentH;
  final belowGap = hasActionBelowRule
      ? kBrandTabHeaderLineToMetaGap + belowActionH
      : kBrandTabHeaderLineToMetaGap +
          scaler.scale(kBrandTabHeaderMetaLineHeight);
  final content = barH +
      kBrandHeaderLineBlockHeight +
      belowGap +
      kBrandTabHeaderBottomPad;
  return content < kBrandTabHeaderMinHeight
      ? kBrandTabHeaderMinHeight
      : content;
}

/// Belka zakładki: ← + logo (nazwa tylko Semantics) / linia 3 px + koral 22×11 /
/// meta.
///
/// Eyebrow („RODZINA …”) nie jest renderowany.
/// Opcjonalnie [actionAboveRule] / [actionBelowRule] — akcje po prawej.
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
          SizedBox(
            height: kBrandTabHeaderBarHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  if (onBack != null)
                    Semantics(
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
                    )
                  else
                    const SizedBox(width: BrandTokens.space8),
                  ExcludeSemantics(
                    child: BrandLogoTile(
                      tileColor: BrandTokens.bg,
                      size: kBrandTabHeaderLogoSize,
                      padding: 1,
                      radius: 0,
                    ),
                  ),
                  // Visible title removed (v7); keep for screen readers.
                  Expanded(
                    child: Semantics(
                      header: true,
                      label: title,
                      child: const SizedBox.expand(),
                    ),
                  ),
                  if (actionAboveRule != null) ...[
                    const SizedBox(width: 8),
                    actionAboveRule!,
                  ],
                ],
              ),
            ),
          ),
          // Linia marki (3 px) z koralowym znacznikiem 22×11 — jak na Starcie.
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
              actionBelowRule != null ? BrandTokens.gutter : 16,
              0,
              actionBelowRule != null ? BrandTokens.gutter : 16,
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
                else if (actionBelowRule == null)
                  Expanded(child: SizedBox(height: metaLineHeight)),
                // Bez mety: pełna szerokość (np. switcher + „Zmiana grafiku”).
                if (actionBelowRule != null)
                  if (metaText != null)
                    actionBelowRule!
                  else
                    Expanded(child: actionBelowRule!),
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
