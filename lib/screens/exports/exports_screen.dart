import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../../theme/brand_tokens.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../providers/exports_provider.dart';
import '../../services/export_pdf_service.dart';
import '../../utils/layout_utils.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/parent_tab_scaffold.dart';
import 'package:coparentes/l10n/app_strings.dart';
import 'package:coparentes/utils/app_snackbar.dart';

class ExportsScreen extends StatefulWidget {
  const ExportsScreen({super.key});

  @override
  State<ExportsScreen> createState() => _ExportsScreenState();
}

class _ExportsScreenState extends State<ExportsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final provider = context.read<ExportsProvider>();
      if (provider.jobs.isEmpty && !provider.isLoading) {
        provider.loadExports();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final exportsProvider = context.watch<ExportsProvider>();

    return ParentTabScaffold(
      title: context.tr('Eksporty'),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('Nowy eksport'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: gridCrossAxisCountFor(context),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.4,
              children: ExportType.values.map((type) {
                return _ExportTypeCard(
                  type: type,
                  onTap: () => _createExport(context, type),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text(
              context.tr('Historia eksportów'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (exportsProvider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (exportsProvider.jobs.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  context.tr('Brak wygenerowanych eksportow.'),
                  style: const TextStyle(color: AppTheme.textSecondary),
                ),
              )
            else
              ...exportsProvider.jobs.map((job) => _ExportJobCard(job: job)),
          ],
        ),
      ),
    );
  }

  Future<void> _createExport(BuildContext context, ExportType type) async {
    final created = await showModalBottomSheet<ExportJob>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ExportConfigSheet(type: type),
    );

    if (!context.mounted || created == null) return;

    final saved = await context.read<ExportsProvider>().saveExportAsPdf(
          created,
          languageCode: Localizations.localeOf(context).languageCode,
        );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showTopSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Pakiet "${created.typeLabel}" zapisany jako PDF.'
              : context.read<ExportsProvider>().error ??
                  context
                      .tr('Eksport utworzony, ale nie udało się zapisać PDF.'),
        ),
        backgroundColor: saved ? AppTheme.successColor : AppTheme.errorColor,
      ),
    );
  }
}

class _ExportTypeCard extends StatelessWidget {
  final ExportType type;
  final VoidCallback onTap;

  const _ExportTypeCard({required this.type, required this.onTap});

  Color get _color {
    switch (type) {
      case ExportType.messages:
        return AppTheme.primaryTeal;
      case ExportType.calendar:
        return AppTheme.parentBColor;
      case ExportType.finances:
        return AppTheme.successColor;
      case ExportType.fullPack:
        return AppTheme.highConflictColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _color.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(type.typeIcon, color: _color, size: 24),
              const SizedBox(height: 8),
              Text(
                type.typeLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _color,
                ),
              ),
              if (type == ExportType.fullPack) ...[
                const SizedBox(height: 2),
                const Text(
                  'PDF',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ExportJobCard extends StatelessWidget {
  final ExportJob job;

  const _ExportJobCard({required this.job});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTeal.withValues(alpha: 0.1),
                    borderRadius: BrandTokens.buttonBorderRadius,
                  ),
                  child: Icon(
                    job.typeIcon,
                    color: AppTheme.primaryTeal,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.typeLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        '${job.fromDate.day}.${job.fromDate.month}.${job.fromDate.year} – ${job.toDate.day}.${job.toDate.month}.${job.toDate.year}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _ExportStatusChip(status: job.status),
              ],
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BrandTokens.buttonBorderRadius,
                  ),
                ),
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 14),
                label: Text(
                  context.tr('Pobierz PDF'),
                  style: const TextStyle(fontSize: 12),
                ),
                onPressed: job.status == 'completed'
                    ? () async {
                        final saved = await context
                            .read<ExportsProvider>()
                            .saveExportAsPdf(
                              job,
                              languageCode:
                                  Localizations.localeOf(context).languageCode,
                            );
                        if (!context.mounted) {
                          return;
                        }

                        final provider = context.read<ExportsProvider>();
                        ScaffoldMessenger.of(context).showTopSnackBar(
                          SnackBar(
                            content: Text(
                              saved
                                  ? context.tr('PDF zapisany na urządzeniu.')
                                  : provider.error ??
                                      context.tr('Nie udało się zapisać PDF.'),
                            ),
                            backgroundColor: saved
                                ? AppTheme.successColor
                                : AppTheme.errorColor,
                          ),
                        );
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExportStatusChip extends StatelessWidget {
  final String status;

  const _ExportStatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    return StatusChip(
      label: _label,
      color: _color,
    );
  }

  String get _label {
    switch (status) {
      case 'completed':
        return 'Gotowy';
      case 'queued':
        return 'W kolejce';
      case 'processing':
        return 'Generowanie';
      case 'failed':
        return 'Błąd';
      default:
        return status;
    }
  }

  Color get _color {
    switch (status) {
      case 'completed':
        return AppTheme.successColor;
      case 'queued':
      case 'processing':
        return AppTheme.warningColor;
      case 'failed':
        return AppTheme.errorColor;
      default:
        return AppTheme.textSecondary;
    }
  }
}

class _ExportConfigSheet extends StatefulWidget {
  final ExportType type;
  const _ExportConfigSheet({required this.type});

  @override
  State<_ExportConfigSheet> createState() => _ExportConfigSheetState();
}

class _ExportConfigSheetState extends State<_ExportConfigSheet> {
  DateTime _fromDate = DateTime.now().subtract(const Duration(days: 90));
  DateTime _toDate = DateTime.now();
  bool _includeAttachments = true;
  bool _isGenerating = false;

  FinanceExportPeriod _period = FinanceExportPeriod.month;
  String? _childId;
  FinancePdfOptions _financeOptions = FinancePdfOptions.sheetDefaults;

  @override
  void initState() {
    super.initState();
    if (widget.type == ExportType.finances) {
      final range = ExportPdfService.rangeForPeriod(_period);
      _fromDate = range.from;
      _toDate = range.to;
    }
  }

  void _applyPeriod(FinanceExportPeriod period) {
    setState(() {
      _period = period;
      if (period != FinanceExportPeriod.custom) {
        final range = ExportPdfService.rangeForPeriod(period);
        _fromDate = range.from;
        _toDate = range.to;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final children =
        context.watch<AppProvider>().currentWorkspace?.children ?? const [];
    final exports = context.watch<ExportsProvider>();
    final progressCurrent = exports.receiptProgressCurrent;
    final progressTotal = exports.receiptProgressTotal;

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${context.tr('Nowy eksport')} – ${widget.type.typeLabel}',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            if (widget.type == ExportType.finances)
              FinanceExportConfigBody(
                period: _period,
                fromDate: _fromDate,
                toDate: _toDate,
                childId: _childId,
                children: children,
                options: _financeOptions,
                onPeriodChanged: _applyPeriod,
                onFromChanged: (d) => setState(() {
                  _period = FinanceExportPeriod.custom;
                  _fromDate = d;
                }),
                onToChanged: (d) => setState(() {
                  _period = FinanceExportPeriod.custom;
                  _toDate = d;
                }),
                onChildChanged: (id) => setState(() => _childId = id),
                onOptionsChanged: (o) => setState(() => _financeOptions = o),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: _DatePickerField(
                      label: context.tr('Od'),
                      date: _fromDate,
                      onChanged: (d) => setState(() => _fromDate = d),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DatePickerField(
                      label: context.tr('Do'),
                      date: _toDate,
                      onChanged: (d) => setState(() => _toDate = d),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: Text(context.tr('Załącz pliki (paragony, dokumenty)')),
                value: _includeAttachments,
                onChanged: (v) => setState(() => _includeAttachments = v),
                activeThumbColor: AppTheme.primaryTeal,
                contentPadding: EdgeInsets.zero,
              ),
            ],
            if (_isGenerating &&
                progressTotal != null &&
                progressTotal > 0) ...[
              const SizedBox(height: 12),
              Text(
                '${context.tr('Pobieranie paragonów…')} $progressCurrent/$progressTotal',
                style: const TextStyle(
                  fontSize: 12,
                  color: BrandTokens.muted,
                ),
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: (progressCurrent ?? 0) / progressTotal,
                color: BrandTokens.action,
                backgroundColor: BrandTokens.parentASoft,
                minHeight: 4,
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: BrandTokens.tap,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BrandTokens.action,
                  foregroundColor: BrandTokens.actionFg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BrandTokens.buttonBorderRadius,
                  ),
                ),
                icon: _isGenerating
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.folder_special),
                label: Text(
                  _isGenerating
                      ? context.tr('Generuję...')
                      : context.tr('Generuj eksport'),
                ),
                onPressed: _isGenerating ? null : _generate,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generate() async {
    setState(() => _isGenerating = true);

    final provider = context.read<ExportsProvider>();
    final created = await provider.createExport(
      type: widget.type,
      fromDate: _fromDate,
      toDate: _toDate,
    );

    if (!mounted) {
      return;
    }

    if (created == null) {
      setState(() => _isGenerating = false);
      Navigator.pop(context);
      return;
    }

    if (widget.type == ExportType.finances) {
      final app = context.read<AppProvider>();
      final children = app.currentWorkspace?.children ?? const [];
      final names = {
        for (final c in children) c.id: c.name,
      };
      final options = _financeOptions.copyWith(
        childId: _childId,
        clearChildId: _childId == null,
        viewerUserId: app.currentUser?.id,
        childNames: names,
      );

      FinanceProvider? finance;
      try {
        finance = context.read<FinanceProvider>();
      } catch (_) {
        finance = null;
      }

      final saved = await provider.saveExportAsPdf(
        created,
        languageCode: Localizations.localeOf(context).languageCode,
        financeOptions: options,
        fetchReceipt: finance == null ? null : (id) => finance!.getReceipt(id),
      );

      if (!mounted) return;
      setState(() => _isGenerating = false);
      // null → parent must not call saveExportAsPdf again (options already applied).
      Navigator.pop(context);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showTopSnackBar(
        SnackBar(
          content: Text(
            saved
                ? context.tr('Raport finansowy zapisany jako PDF.')
                : provider.error ?? context.tr('Nie udało się zapisać PDF.'),
          ),
          backgroundColor: saved ? BrandTokens.plus : BrandTokens.action,
        ),
      );
      return;
    }

    setState(() => _isGenerating = false);
    Navigator.pop(context, created);
  }
}

/// Public finance-export filters (Stage 5f goldens + sheet body).
class FinanceExportConfigBody extends StatelessWidget {
  final FinanceExportPeriod period;
  final DateTime fromDate;
  final DateTime toDate;
  final String? childId;
  final List<ChildProfile> children;
  final FinancePdfOptions options;
  final ValueChanged<FinanceExportPeriod> onPeriodChanged;
  final ValueChanged<DateTime> onFromChanged;
  final ValueChanged<DateTime> onToChanged;
  final ValueChanged<String?> onChildChanged;
  final ValueChanged<FinancePdfOptions> onOptionsChanged;

  const FinanceExportConfigBody({
    super.key,
    required this.period,
    required this.fromDate,
    required this.toDate,
    required this.childId,
    required this.children,
    required this.options,
    required this.onPeriodChanged,
    required this.onFromChanged,
    required this.onToChanged,
    required this.onChildChanged,
    required this.onOptionsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('Okres'),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: BrandTokens.ink,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _PeriodChip(
              label: context.tr('Miesiąc'),
              selected: period == FinanceExportPeriod.month,
              onTap: () => onPeriodChanged(FinanceExportPeriod.month),
            ),
            _PeriodChip(
              label: context.tr('Kwartał'),
              selected: period == FinanceExportPeriod.quarter,
              onTap: () => onPeriodChanged(FinanceExportPeriod.quarter),
            ),
            _PeriodChip(
              label: context.tr('Rok'),
              selected: period == FinanceExportPeriod.year,
              onTap: () => onPeriodChanged(FinanceExportPeriod.year),
            ),
            _PeriodChip(
              label: context.tr('Własny'),
              selected: period == FinanceExportPeriod.custom,
              onTap: () => onPeriodChanged(FinanceExportPeriod.custom),
            ),
          ],
        ),
        if (period == FinanceExportPeriod.custom) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _DatePickerField(
                  label: context.tr('Od'),
                  date: fromDate,
                  onChanged: onFromChanged,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DatePickerField(
                  label: context.tr('Do'),
                  date: toDate,
                  onChanged: onToChanged,
                ),
              ),
            ],
          ),
        ] else ...[
          const SizedBox(height: 8),
          Text(
            '${fromDate.day}.${fromDate.month}.${fromDate.year} – ${toDate.day}.${toDate.month}.${toDate.year}',
            style: const TextStyle(fontSize: 12, color: BrandTokens.muted),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          context.tr('Dziecko'),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: BrandTokens.ink,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String?>(
          key: ValueKey<String>(childId ?? 'all'),
          initialValue: childId,
          isExpanded: true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.zero,
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(context.tr('Wszystkie dzieci')),
            ),
            ...children.map(
              (c) => DropdownMenuItem<String?>(
                value: c.id,
                child: Text(c.name),
              ),
            ),
          ],
          onChanged: onChildChanged,
        ),
        const SizedBox(height: 16),
        Text(
          context.tr('Sekcje PDF'),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: BrandTokens.ink,
          ),
        ),
        const SizedBox(height: 4),
        _FinanceCheck(
          label: context.tr('Podsumowanie i saldo'),
          value: options.includeSummary,
          onChanged: (v) =>
              onOptionsChanged(options.copyWith(includeSummary: v)),
        ),
        _FinanceCheck(
          label: context.tr('Podział na dzieci'),
          value: options.includeByChild,
          onChanged: (v) =>
              onOptionsChanged(options.copyWith(includeByChild: v)),
        ),
        _FinanceCheck(
          label: context.tr('Podział na kategorie'),
          value: options.includeByCategory,
          onChanged: (v) =>
              onOptionsChanged(options.copyWith(includeByCategory: v)),
        ),
        _FinanceCheck(
          label: context.tr('Lista wydatków'),
          value: options.includeExpenseList,
          onChanged: (v) =>
              onOptionsChanged(options.copyWith(includeExpenseList: v)),
        ),
        _FinanceCheck(
          label: context.tr('Komentarze i sporne'),
          value: options.includeCommentsAndDisputes,
          onChanged: (v) => onOptionsChanged(
            options.copyWith(includeCommentsAndDisputes: v),
          ),
        ),
        _FinanceCheck(
          label: context.tr('Zdjęcia paragonów'),
          value: options.includeReceiptPhotos,
          onChanged: (v) =>
              onOptionsChanged(options.copyWith(includeReceiptPhotos: v)),
        ),
      ],
    );
  }
}

class _FinanceCheck extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _FinanceCheck({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: BrandTokens.action,
      title: Text(
        label,
        style: const TextStyle(fontSize: 14, color: BrandTokens.ink),
      ),
      value: value,
      onChanged: (v) => onChanged(v ?? false),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? BrandTokens.action : BrandTokens.paper,
      borderRadius: BrandTokens.buttonBorderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: BrandTokens.buttonBorderRadius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: BrandTokens.tap,
            minWidth: BrandTokens.tap,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BrandTokens.buttonBorderRadius,
              border: Border.all(
                color: selected ? BrandTokens.action : BrandTokens.hair,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? BrandTokens.actionFg : BrandTokens.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  const _DatePickerField({
    required this.label,
    required this.date,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
        );
        if (picked != null) onChanged(picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BrandTokens.buttonBorderRadius,
          border: Border.all(color: AppTheme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${date.day}.${date.month}.${date.year}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
