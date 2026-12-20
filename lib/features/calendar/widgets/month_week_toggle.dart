import 'package:flutter/material.dart';

import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';
import '../../../../widgets/brand_segmented_control.dart';
import 'package:coparentes/l10n/app_strings.dart';

enum CalendarViewMode { month, week }

class MonthWeekToggle extends StatelessWidget {
  final CalendarViewMode mode;
  final ValueChanged<CalendarViewMode> onChanged;

  /// Jasne tło (kalendarz rodzica): [BrandSegmentedControl].
  /// Domyślnie false — tekstowy wariant w nagłówku dziecka.
  final bool onLightGround;

  /// Szerokość przełącznika na jasnym tle. Null = wypełnij dostępną szerokość.
  final double? width;

  const MonthWeekToggle({
    super.key,
    required this.mode,
    required this.onChanged,
    this.onLightGround = false,
    this.width = 216,
  });

  @override
  Widget build(BuildContext context) {
    if (onLightGround) {
      return BrandSegmentedControl(
        width: width,
        selectedIndex: mode == CalendarViewMode.week ? 1 : 0,
        labels: [
          context.tr('Miesiąc'),
          context.tr('Tydzień'),
        ],
        onChanged: (i) => onChanged(
          i == 0 ? CalendarViewMode.month : CalendarViewMode.week,
        ),
      );
    }

    return Semantics(
      label: context.tr('Widok kalendarza'),
      child: Flex(
        direction: MediaQuery.textScalerOf(context).scale(10) >= 13
            ? Axis.vertical
            : Axis.horizontal,
        mainAxisSize: MainAxisSize.min,
        children: [
          _ChildTextSegment(
            label: context.tr('Miesiąc'),
            selected: mode == CalendarViewMode.month,
            onTap: () => onChanged(CalendarViewMode.month),
          ),
          _ChildTextSegment(
            label: context.tr('Tydzień'),
            selected: mode == CalendarViewMode.week,
            onTap: () => onChanged(CalendarViewMode.week),
          ),
        ],
      ),
    );
  }
}

class _ChildTextSegment extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChildTextSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
