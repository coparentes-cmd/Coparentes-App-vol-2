import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/models.dart';
import '../../../providers/app_provider.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../calendar/widgets/month_week_toggle.dart';
import '../widgets/child_destination_header.dart';
import '../widgets/child_parent_names.dart';
import '../widgets/child_stone_palette.dart';
import 'package:coparentes/l10n/app_strings.dart';

/// Calendar destination header — matches Kalendarz stone (Teal §9 / T6).
class ChildCalendarHeader extends StatelessWidget {
  final CalendarViewMode viewMode;
  final ValueChanged<CalendarViewMode> onViewModeChanged;
  final VoidCallback onBackToStart;

  const ChildCalendarHeader({
    super.key,
    required this.viewMode,
    required this.onViewModeChanged,
    required this.onBackToStart,
  });

  @override
  Widget build(BuildContext context) {
    final workspace = context.watch<AppProvider>().currentWorkspace;
    final labelA = ChildParentNames.legendWith(
      workspace,
      UserRole.parentA,
    );
    final labelB = ChildParentNames.legendWith(
      workspace,
      UserRole.parentB,
    );

    final toggle = MonthWeekToggle(
      mode: viewMode,
      onChanged: onViewModeChanged,
      onLightGround: true,
    );
    final legend = Wrap(
      spacing: 16,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _LegendDot(color: BrandTokens.calendarFillA, label: labelA),
        _LegendDot(color: BrandTokens.calendarFillB, label: labelB),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(10);
        // Keep toggle under the title when width or text scale is tight.
        final narrow = constraints.maxWidth < 420 || textScale >= 13;
        return ChildDestinationHeader(
          background: ChildStonePalette.calendarFill,
          foreground: ChildStonePalette.calendarText,
          title: context.tr('Kalendarz'),
          onBackToStart: onBackToStart,
          trailing: narrow ? null : toggle,
          belowTitle: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              legend,
              if (narrow) ...[
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerLeft, child: toggle),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.42,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 12, height: 12, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: BrandTextChild.small.copyWith(color: BrandTokens.onColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
