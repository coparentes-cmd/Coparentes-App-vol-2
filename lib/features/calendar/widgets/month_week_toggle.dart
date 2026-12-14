import 'package:flutter/material.dart';

import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';
import 'package:coparentes/l10n/app_strings.dart';

enum CalendarViewMode { month, week }

class MonthWeekToggle extends StatelessWidget {
  final CalendarViewMode mode;
  final ValueChanged<CalendarViewMode> onChanged;

  /// Jasne tło (kalendarz rodzica): obrys brand, wybrany = wypełnienie brand.
  /// Domyślnie false — ciemny nagłówek panelu dziecka bez zmian.
  final bool onLightGround;

  const MonthWeekToggle({
    super.key,
    required this.mode,
    required this.onChanged,
    this.onLightGround = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.tr('Widok kalendarza'),
      child: Flex(
        // Przy dużym tekście segmenty mogą przejść pod siebie (dziecko + rodzic).
        direction: MediaQuery.textScalerOf(context).scale(10) >= 13
            ? Axis.vertical
            : Axis.horizontal,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Segment(
            label: context.tr('Miesiąc'),
            selected: mode == CalendarViewMode.month,
            onTap: () => onChanged(CalendarViewMode.month),
            onLightGround: onLightGround,
          ),
          _Segment(
            label: context.tr('Tydzień'),
            selected: mode == CalendarViewMode.week,
            onTap: () => onChanged(CalendarViewMode.week),
            onLightGround: onLightGround,
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool onLightGround;

  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
    this.onLightGround = false,
  });

  @override
  Widget build(BuildContext context) {
    if (onLightGround) {
      return SizedBox(
        height: BrandTokens.tap,
        child: Material(
          color: selected ? BrandTokens.brand : BrandTokens.bg,
          shape: RoundedRectangleBorder(
            borderRadius: BrandTokens.buttonBorderRadius,
            side: const BorderSide(
              color: BrandTokens.brand,
              width: BrandTokens.lineWidth,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: BrandTokens.buttonBorderRadius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: BrandText.s.copyWith(
                    color: selected ? BrandTokens.onBrand : BrandTokens.brand,
                    fontWeight: FontWeight.w600,
                    fontVariations: const [FontVariation('wght', 600)],
                    height: 1.0,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    // Child calendar (mint header): text-only segments, dark green, no fill.
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: BrandTokens.tap),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BrandTokens.space12,
              vertical: BrandTokens.space8,
            ),
            child: Center(
              child: Text(
                label,
                style: BrandTextChild.bodyStrong.copyWith(
                  color: selected
                      ? BrandTokens.brand
                      : BrandTokens.brand.withValues(alpha: 0.65),
                  fontSize: 17,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  fontVariations: [
                    FontVariation('wght', selected ? 700 : 600),
                  ],
                  height: 1.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
