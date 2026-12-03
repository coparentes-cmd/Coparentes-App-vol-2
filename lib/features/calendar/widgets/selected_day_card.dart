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
                    constraints: const BoxConstraints(
                      minWidth: BrandTokens.tap,
                      minHeight: BrandTokens.tap,
                    ),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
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
              ...sortedEvents.map((e) {
                final timeLabel = formatEventTimeLabel(e.startDate);
                String? childLabel;
                if (e.childId != null) {
                  for (final child in children) {
                    if (child.id == e.childId) {
                      childLabel = child.name.split(' ').first;
                      break;
                    }
                  }
                }
                final titleCore =
                    timeLabel == null ? e.title : '$timeLabel  ${e.title}';
                final titleText =
                    childLabel == null ? titleCore : '$titleCore · $childLabel';
                final canModify = !isReadOnly &&
                    userId != null &&
                    e.createdBy == userId &&
                    e.deletedAt == null;
                return Padding(
                  padding: const EdgeInsets.only(bottom: BrandTokens.space8),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onDoubleTap: onEventDoubleTap == null
                              ? null
                              : () => onEventDoubleTap!(e),
                          behavior: HitTestBehavior.opaque,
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
                              if (e.description != null)
                                Text(
                                  e.description!,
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
                      if (canModify)
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          color: BrandTokens.action,
                          onPressed: () => _confirmDelete(context, e),
                          constraints: const BoxConstraints(
                            minWidth: BrandTokens.tap,
                            minHeight: BrandTokens.tap,
                          ),
                        ),
                    ],
                  ),
                );
              })
            else
              Text(
                context.tr('Brak zdarzeń tego dnia'),
                style: BrandText.small.copyWith(color: BrandTokens.muted),
              ),
            if (onAddEvent != null) ...[
              const SizedBox(height: BrandTokens.space12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('Dodaj termin'),
                      style: BrandText.body.copyWith(color: BrandTokens.muted),
                    ),
                  ),
                  SizedBox(
                    width: BrandTokens.tap,
                    height: BrandTokens.tap,
                    child: Material(
                      color: BrandTokens.action,
                      child: InkWell(
                        onTap: onAddEvent,
                        child: const Icon(
                          Icons.add,
                          color: BrandTokens.creamLight,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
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
