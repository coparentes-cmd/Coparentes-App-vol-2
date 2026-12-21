import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../l10n/locale_policy.dart';
import '../../../../models/models.dart';
import '../../../../providers/app_provider.dart';
import '../../../../theme/brand_text.dart';
import '../../../../theme/brand_tokens.dart';
import '../../../../utils/calendar_date_utils.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';

class SelectedDayCard extends StatelessWidget {
  final DateTime day;
  final CustodySlot? slot;
  final List<CalendarEvent> events;
  final bool isException;
  final bool isPending;
  final bool isReadOnly;
  final ValueChanged<CalendarEvent>? onEventDoubleTap;
  final VoidCallback? onAddEvent;
  final VoidCallback? onClose;

  const SelectedDayCard({
    super.key,
    required this.day,
    required this.slot,
    required this.events,
    this.isException = false,
    this.isPending = false,
    this.isReadOnly = false,
    this.onEventDoubleTap,
    this.onAddEvent,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    // Inline „Dodaj termin” ukryte — dodawanie przez FAB (bez dublowania „+”).
    final _ = onAddEvent;
    final sortedEvents = List<CalendarEvent>.from(events)
      ..sort((a, b) => compareEventTimes(a.startDate, b.startDate));
    final workspace = context.watch<AppProvider>().currentWorkspace;
    final children = workspace?.children ?? const [];
    final userId = context.watch<AppProvider>().currentUser?.id;
    final isParentA = slot?.custodian == UserRole.parentA;
    final chipBg = slot == null
        ? BrandTokens.hair
        : (isParentA ? BrandTokens.parentA : BrandTokens.parentB);
    final chipFg = slot == null
        ? BrandTokens.muted
        : (isParentA ? BrandTokens.creamLight : BrandTokens.olive);
    final label = slot == null ? null : (isParentA ? 'U Mamy' : 'U Taty');
    // Kafelek daty przy wydarzeniu — jak na Start (fill opieki + ramka ink).
    final eventDateFill = slot == null
        ? BrandTokens.bg
        : (isParentA ? BrandTokens.calendarFillA : BrandTokens.calendarFillB);

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: BrandTokens.bg,
        border: Border(
          top: BorderSide(color: BrandTokens.brand, width: 1),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(BrandTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    context.tr('Wybrany dzień'),
                    style: BrandText.hero.copyWith(
                      color: BrandTokens.ink,
                      fontSize: 24,
                      fontWeight: FontWeight.w400,
                      fontVariations: const [
                        FontVariation('opsz', 24),
                        FontVariation('wght', 400),
                      ],
                      height: 1.15,
                    ),
                  ),
                ),
                if (onClose != null)
                  IconButton(
                    tooltip: context.tr('Zamknij'),
                    onPressed: onClose,
                    icon: const Icon(Icons.close),
                    color: BrandTokens.olive,
                    padding: EdgeInsets.zero,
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
            Text(
              _formatDayHeader(context, day),
              style: BrandText.h2.copyWith(
                color: BrandTokens.olive,
                fontSize: 24,
              ),
            ),
            if (isException || isPending) ...[
              const SizedBox(height: BrandTokens.space8),
              Wrap(
                spacing: BrandTokens.space8,
                children: [
                  if (isException)
                    _StatusTag(
                      label: context.tr('Wyjątek'),
                      bg: BrandTokens.solaceSoft,
                      fg: BrandTokens.warn,
                    ),
                  if (isPending)
                    _StatusTag(
                      label: context.tr('Oczekuje akceptacji'),
                      bg: BrandTokens.solaceSoft,
                      fg: BrandTokens.warn,
                    ),
                ],
              ),
            ],
            if (slot != null && label != null) ...[
              const SizedBox(height: BrandTokens.space12),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: BrandTokens.space8,
                runSpacing: BrandTokens.space4,
                children: [
                  Text(
                    context.tr('Opieka'),
                    style: BrandText.small.copyWith(color: BrandTokens.muted),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    color: chipBg,
                    child: Text(
                      context.tr(label).toUpperCase(),
                      style: BrandText.tag.copyWith(color: chipFg),
                    ),
                  ),
                  if (slot!.handoverTime != null)
                    Text(
                      '${context.tr('Przekazanie')}: ${slot!.handoverTime}',
                      overflow: TextOverflow.ellipsis,
                      style: BrandText.small.copyWith(
                        color: BrandTokens.muted,
                      ),
                    ),
                ],
              ),
              if (slot!.handoverLocation != null) ...[
                const SizedBox(height: BrandTokens.space4),
                Text(
                  context.tr(slot!.handoverLocation!),
                  overflow: TextOverflow.ellipsis,
                  style: BrandText.small.copyWith(color: BrandTokens.muted),
                ),
              ],
            ],
            const SizedBox(height: BrandTokens.space12),
            const Divider(height: 1, color: BrandTokens.hair),
            const SizedBox(height: BrandTokens.space12),
            if (sortedEvents.isNotEmpty)
              for (var i = 0; i < sortedEvents.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: BrandTokens.brand,
                  ),
                _SelectedDayEventRow(
                  day: day,
                  event: sortedEvents[i],
                  eventDateFill: eventDateFill,
                  children: children,
                  userId: userId,
                  isReadOnly: isReadOnly,
                  onEventDoubleTap: onEventDoubleTap,
                  onDelete: (e) => _confirmDelete(context, e),
                ),
              ]
            else
              Text(
                context.tr('Brak zdarzeń tego dnia'),
                style: BrandText.small.copyWith(color: BrandTokens.muted),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, CalendarEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: BrandTokens.paper,
        title: Text(context.tr('Usunąć zdarzenie?')),
        content: Text(event.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('Anuluj')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: BrandTokens.action),
            child: Text(context.tr('Usuń')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final ok = await context.read<CalendarProvider>().deleteEvent(event.id);
    if (!context.mounted) {
      return;
    }
    if (!ok) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Nie udało się usunąć zdarzenia.')),
        ),
      );
    }
  }

  String _formatDayHeader(BuildContext context, DateTime date) {
    final locale = dateFormattingLocale(Localizations.localeOf(context));
    final raw = DateFormat('EEEE, d MMMM', locale).format(date);
    if (raw.isEmpty) {
      return raw;
    }
    return '${raw[0].toUpperCase()}${raw.substring(1)}';
  }
}

class _SelectedDayEventRow extends StatelessWidget {
  final DateTime day;
  final CalendarEvent event;
  final Color eventDateFill;
  final List<ChildProfile> children;
  final String? userId;
  final bool isReadOnly;
  final ValueChanged<CalendarEvent>? onEventDoubleTap;
  final ValueChanged<CalendarEvent> onDelete;

  const _SelectedDayEventRow({
    required this.day,
    required this.event,
    required this.eventDateFill,
    required this.children,
    required this.userId,
    required this.isReadOnly,
    required this.onEventDoubleTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final timeLabel = formatEventTimeLabel(event.startDate);
    String? childLabel;
    if (event.childId != null) {
      for (final child in children) {
        if (child.id == event.childId) {
          childLabel = child.name.split(' ').first;
          break;
        }
      }
    }
    final titleCore =
        timeLabel == null ? event.title : '$timeLabel  ${event.title}';
    final titleText =
        childLabel == null ? titleCore : '$titleCore · $childLabel';
    final canModify = !isReadOnly &&
        userId != null &&
        event.createdBy == userId &&
        event.deletedAt == null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BrandTokens.space8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: 36,
              height: 40,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: eventDateFill,
                  borderRadius: BorderRadius.circular(BrandTokens.radiusTile),
                  border: Border.all(
                    color: BrandTokens.ink,
                    width: BrandTokens.hairlineWidth,
                  ),
                ),
                child: Center(
                  child: Text(
                    '${day.day}',
                    style: BrandText.hero.copyWith(
                      color: BrandTokens.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w400,
                      fontVariations: const [
                        FontVariation('opsz', 17),
                        FontVariation('wght', 400),
                      ],
                      height: 1.0,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: BrandTokens.space12),
          Expanded(
            child: GestureDetector(
              onDoubleTap: onEventDoubleTap == null
                  ? null
                  : () => onEventDoubleTap!(event),
              behavior: HitTestBehavior.opaque,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: BrandTokens.tap),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleText,
                      style: BrandText.bodyStrong.copyWith(
                        color: BrandTokens.ink,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (event.description != null)
                      Text(
                        event.description!,
                        style: BrandText.small.copyWith(
                          color: BrandTokens.muted,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (canModify)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              color: BrandTokens.action,
              onPressed: () => onDelete(event),
              constraints: const BoxConstraints(
                minWidth: BrandTokens.tap,
                minHeight: BrandTokens.tap,
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusTag extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _StatusTag({
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      color: bg,
      child: Text(
        label.toUpperCase(),
        style: BrandText.tag.copyWith(color: fg),
      ),
    );
  }
}
