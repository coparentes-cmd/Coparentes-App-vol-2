import 'package:flutter/material.dart';

import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';
import 'package:coparentes/l10n/app_strings.dart';

enum CalendarViewMode { month, week }

class MonthWeekToggle extends StatelessWidget {
  final CalendarViewMode mode;
  final ValueChanged<CalendarViewMode> onChanged;

  const MonthWeekToggle({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.tr('Widok kalendarza'),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Segment(
            label: context.tr('Miesiąc'),
            selected: mode == CalendarViewMode.month,
            onTap: () => onChanged(CalendarViewMode.month),
          ),
          _Segment(
            label: context.tr('Tydzień'),
            selected: mode == CalendarViewMode.week,
            onTap: () => onChanged(CalendarViewMode.week),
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

  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? BrandTokens.action : Colors.transparent,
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
                style: BrandText.tabActive.copyWith(
                  color: selected
                      ? BrandTokens.creamLight
                      : BrandTokens.creamLight.withValues(alpha: 0.85),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
