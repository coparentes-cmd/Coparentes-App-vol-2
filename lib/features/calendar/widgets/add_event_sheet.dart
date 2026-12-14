import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../models/models.dart';
import '../../../../providers/app_provider.dart';
import '../../../../providers/calendar_provider.dart';
import '../../../../theme/app_theme.dart';
import '../../../../theme/brand_tokens.dart';
import '../../../../utils/calendar_date_utils.dart';
import '../../../../widgets/common_widgets.dart';

import '../calendar_helpers.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';

class AddEventSheet extends StatefulWidget {
  final DateTime selectedDay;
  final CalendarEvent? event;

  const AddEventSheet({
    required this.selectedDay,
    this.event,
  });

  @override
  State<AddEventSheet> createState() => AddEventSheetState();
}

class AddEventSheetState extends State<AddEventSheet> {
  final _titleController = TextEditingController();
  final _titleFocusNode = FocusNode();
  late EventType _selectedType;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  /// null = no specific child = "all children"
  String? _selectedChildId;
  bool _isSubmitting = false;
  int _hintIndex = 0;
  Timer? _hintTimer;

  bool get _isEditing => widget.event != null;

  bool get _showCyclingPlaceholder =>
      !_isEditing &&
      _titleController.text.isEmpty &&
      !_titleFocusNode.hasFocus;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    _selectedChildId = event?.childId;
    if (event != null) {
      _titleController.text = event.title;
      _selectedType = event.type;
      final localStart = event.startDate.toLocal();
      _selectedDate = calendarDayFrom(localStart);
      _selectedTime = TimeOfDay(
        hour: localStart.hour,
        minute: localStart.minute,
      );
    } else {
      _selectedType = EventType.other;
      _selectedDate = calendarDayFrom(widget.selectedDay);
      _selectedTime = const TimeOfDay(hour: 9, minute: 0);
    }
    _titleController.addListener(_onTitleChanged);
    _titleFocusNode.addListener(_onTitleFocusChanged);
    _startHintTimer();
  }

  void _startHintTimer() {
    if (AiTips.calendarPlaceholders.length <= 1) {
      return;
    }
    _hintTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (!mounted || !_showCyclingPlaceholder) {
        return;
      }
      setState(() {
        _hintIndex = (_hintIndex + 1) % AiTips.calendarPlaceholders.length;
      });
    });
  }

  void _onTitleChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onTitleFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _titleController.removeListener(_onTitleChanged);
    _titleFocusNode.removeListener(_onTitleFocusChanged);
    _titleController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    // Provisional range (no project-wide calendar-event standard):
    // 1 year back / 2 years forward — confirm before treating as permanent.
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() => _selectedDate = calendarDayFrom(picked));
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      initialEntryMode: TimePickerEntryMode.inputOnly,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: true,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(context.tr('Podaj tytuł zdarzenia.')),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }
    if (_isSubmitting) {
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final startDate = calendarDateTimeFrom(
        day: _selectedDate,
        hour: _selectedTime.hour,
        minute: _selectedTime.minute,
      );
      final app = context.read<AppProvider>();
      final calendar = context.read<CalendarProvider>();
      if (_isEditing) {
        final existing = widget.event!;
        if (app.isDemoMode || existing.id.startsWith('local_evt_')) {
          calendar.updateLocalEvent(
            id: existing.id,
            title: title,
            startDate: startDate,
            type: _selectedType,
            description: existing.description,
            endDate: existing.endDate,
            childId: _selectedChildId,
            location: existing.location,
          );
        } else {
          await calendar.updateEvent(
            id: existing.id,
            title: title,
            startDate: startDate,
            type: _selectedType,
            description: existing.description,
            endDate: existing.endDate,
            childId: _selectedChildId,
            location: existing.location,
          );
        }
      } else if (app.isDemoMode) {
        calendar.addLocalEvent(
          title: title,
          startDate: startDate,
          type: _selectedType,
          createdBy: app.currentUser?.id ?? 'demo',
          childId: _selectedChildId,
        );
      } else {
        await calendar.addEvent(
          title: title,
          startDate: startDate,
          type: _selectedType,
          childId: _selectedChildId,
        );
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? context.tr('Zdarzenie zostało zaktualizowane') : context.tr('Zdarzenie zostało dodane'),
          ),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(context.tr(calendarActionError(error, 'zdarzenia'))),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hintText = _showCyclingPlaceholder
        ? AiTips.calendarPlaceholders[
            _hintIndex % AiTips.calendarPlaceholders.length]
        : null;
    final children =
        context.watch<AppProvider>().currentWorkspace?.children ?? const [];

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Edit mode only: sheet title (mirrors add_expense_sheet title pattern).
          // New-event mode: no separate header — description field is the top.
          if (_isEditing) ...[
            Text(
              context.tr('Edytuj zdarzenie'),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _titleController,
            focusNode: _titleFocusNode,
            maxLength: 200,
            style: const TextStyle(fontSize: 17, color: AppTheme.textPrimary),
            textAlignVertical: TextAlignVertical.center,
            decoration: InputDecoration(
              labelText: context.tr('Opis zdarzenia'),
              labelStyle: const TextStyle(fontSize: 16),
              floatingLabelBehavior: FloatingLabelBehavior.always,
              hintText: hintText,
              hintStyle: const TextStyle(
                fontSize: 16,
                color: AppTheme.textHint,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: _pickDate,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: context.tr('Data'),
                labelStyle: const TextStyle(fontSize: 16),
              ),
              child: Text(
                '${_selectedDate.day}.${_selectedDate.month}.${_selectedDate.year}',
                style: const TextStyle(
                  fontSize: 17,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.access_time,
              color: AppTheme.textSecondary,
              size: 24,
            ),
            title: Text(
              context.tr('Godzina'),
              style: const TextStyle(fontSize: 16),
            ),
            subtitle: Text(
              _formatTime(_selectedTime),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            trailing: const Icon(Icons.chevron_right, size: 24),
            onTap: _pickTime,
          ),
          if (_selectedTime.hour == 0 && _selectedTime.minute == 0)
            Padding(
              padding: const EdgeInsets.only(left: 40, bottom: 4),
              child: Text(
                context.tr(
                  'Północ (00:00) będzie wyświetlana jako wydarzenie całodniowe',
                ),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          if (children.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              context.tr('Dziecko (opcjonalnie)'),
              style: const TextStyle(
                fontSize: 16,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: Text(
                    context.tr('Wszystkie dzieci'),
                    style: const TextStyle(fontSize: 15),
                  ),
                  selected: _selectedChildId == null,
                  onSelected: (_) => setState(() => _selectedChildId = null),
                  backgroundColor: Colors.white,
                  selectedColor:
                      AppTheme.primaryTeal.withValues(alpha: 0.15),
                  checkmarkColor: AppTheme.primaryTeal,
                  shape: RoundedRectangleBorder(
                    borderRadius: BrandTokens.buttonBorderRadius,
                  ),
                  side: BorderSide(
                    color: _selectedChildId == null
                        ? Colors.transparent
                        : AppTheme.dividerColor,
                  ),
                ),
                ...children.map(
                  (child) {
                    final selected = _selectedChildId == child.id;
                    return ChoiceChip(
                      label: Text(
                        child.name.split(' ').first,
                        style: const TextStyle(fontSize: 15),
                      ),
                      selected: selected,
                      onSelected: (value) => setState(() {
                        _selectedChildId = value ? child.id : null;
                      }),
                      backgroundColor: Colors.white,
                      selectedColor:
                          AppTheme.primaryTeal.withValues(alpha: 0.15),
                      checkmarkColor: AppTheme.primaryTeal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BrandTokens.buttonBorderRadius,
                      ),
                      side: BorderSide(
                        color: selected
                            ? Colors.transparent
                            : AppTheme.dividerColor,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              shape: RoundedRectangleBorder(borderRadius: BrandTokens.buttonBorderRadius),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEditing ? context.tr('Zapisz zmiany') : context.tr('Dodaj zdarzenie')),
            ),
          ),
        ],
      ),
    );
  }
}
