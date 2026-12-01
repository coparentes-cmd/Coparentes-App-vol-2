import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_strings.dart';
import '../../../models/models.dart';
import '../../../providers/app_provider.dart';
import '../../../providers/calendar_provider.dart';
import '../../../providers/documents_provider.dart';
import '../../../providers/finance_provider.dart';
import '../../../providers/messaging_provider.dart';
import '../../../providers/report_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/brand_text.dart';
import '../../../theme/brand_tokens.dart';
import '../../../utils/app_snackbar.dart';
import '../../../utils/share_pdf_file.dart';
import '../../../widgets/booking_style_calendar_picker.dart';
import '../../../widgets/mini_calendar_date_sheet.dart';
import '../widgets/section_header.dart';
import '../widgets/settings_checkbox_row.dart';
import '../widgets/settings_divider.dart';
import 'settings_section_scaffold.dart';

class ReportsSettingsSection extends StatefulWidget {
  const ReportsSettingsSection({super.key});

  @override
  State<ReportsSettingsSection> createState() => _ReportsSettingsSectionState();
}

class _ReportsSettingsSectionState extends State<ReportsSettingsSection> {
  bool _refusedChild = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final role = context.read<AppProvider>().currentUser?.role;
      if (role != UserRole.child) return;
      setState(() => _refusedChild = true);
      final messenger = ScaffoldMessenger.maybeOf(context);
      final message = context.tr('Raporty są dostępne tylko dla rodziców.');
      Navigator.of(context).pop();
      messenger?.showTopSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    });
  }

  Future<void> _pickFrom(ReportProvider report) async {
    final result = await showMiniCalendarSheet(
      context: context,
      mode: BookingCalendarMode.range,
      accentColor: BrandTokens.action,
      title: context.tr('Od'),
      subtitle: context.tr('Wybierz dzień.'),
      initialMonth: report.fromDate,
      rangeStart: report.fromDate,
      rangeEnd: report.fromDate,
      requireCompleteRange: false,
    );
    if (result?.rangeStart == null || !mounted) return;
    report.setFromDate(result!.rangeStart!);
  }

  Future<void> _pickTo(ReportProvider report) async {
    final result = await showMiniCalendarSheet(
      context: context,
      mode: BookingCalendarMode.range,
      accentColor: BrandTokens.action,
      title: context.tr('Do'),
      subtitle: context.tr('Wybierz dzień.'),
      initialMonth: report.toDate,
      rangeStart: report.toDate,
      rangeEnd: report.toDate,
      requireCompleteRange: false,
    );
    if (result?.rangeStart == null || !mounted) return;
    report.setToDate(result!.rangeStart!);
  }

  Future<void> _download(ReportProvider report) async {
    final outcome = await report.generateAndShare(
      calendar: context.read<CalendarProvider>(),
      finance: context.read<FinanceProvider>(),
      messaging: context.read<MessagingProvider>(),
      documents: context.read<DocumentsProvider>(),
      app: context.read<AppProvider>(),
      languageCode: Localizations.localeOf(context).languageCode,
    );
    if (!mounted) return;
    if (outcome == null) {
      _showReportSnackBar(
        report.error ?? context.tr('Nie udało się wygenerować raportu.'),
        backgroundColor: AppTheme.errorColor,
      );
      return;
    }
    final message = switch (outcome) {
      SharePdfOutcome.shared => context.tr('Raport udostępniony.'),
      SharePdfOutcome.dismissed =>
        context.tr('Udostępnianie anulowane.'),
      SharePdfOutcome.unavailable =>
        context.tr('Udostępnianie niedostępne na tym urządzeniu.'),
    };
    final ok = outcome == SharePdfOutcome.shared;
    _showReportSnackBar(
      message,
      backgroundColor: ok ? AppTheme.successColor : BrandTokens.ink,
    );
  }

  /// Mid-screen floating snack — after the share sheet, the global top helper
  /// often lands under the home indicator and is unreadable.
  void _showReportSnackBar(String message, {required Color backgroundColor}) {
    final messenger = ScaffoldMessenger.of(context);
    final size = MediaQuery.sizeOf(context);
    final side = size.width < 360 ? 8.0 : 16.0;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(
          side,
          0,
          side,
          size.height * 0.42,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(BrandTokens.radius)),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  String _formatDay(DateTime day) =>
      '${day.day.toString().padLeft(2, '0')}.${day.month.toString().padLeft(2, '0')}.${day.year}';

  @override
  Widget build(BuildContext context) {
    if (_refusedChild) {
      return const SizedBox.shrink();
    }

    final report = context.watch<ReportProvider>();
    final summary = reportPeriodSummary(report.fromDate, report.toDate);

    return SettingsSectionScaffold(
      groupName: context.tr('Raporty'),
      eyebrow: context.tr('USTAWIENIA · RAPORTY'),
      subtitle: context.tr(
        'Wybierz zakładki i okres. Dostaniesz jeden plik PDF.',
      ),
      body: ListView(
        children: [
          SectionHeader(title: context.tr('ZAKŁADKI')),
          SettingsCheckboxRow(
            key: const Key('report_tab_calendar'),
            label: context.tr('Kalendarz'),
            hint: context.tr('wydarzenia i opieka z wybranego okresu'),
            value: report.isSelected(ReportTab.calendar),
            onChanged: report.isGenerating
                ? null
                : (v) => report.toggleTab(ReportTab.calendar, v),
          ),
          SettingsCheckboxRow(
            key: const Key('report_tab_finances'),
            label: context.tr('Finanse'),
            hint: context.tr('wydatki i saldo z wybranego okresu'),
            value: report.isSelected(ReportTab.finances),
            onChanged: report.isGenerating
                ? null
                : (v) => report.toggleTab(ReportTab.finances, v),
          ),
          SettingsCheckboxRow(
            key: const Key('report_tab_messages'),
            label: context.tr('Czat'),
            hint: context.tr('wiadomości z wybranego okresu'),
            value: report.isSelected(ReportTab.messages),
            onChanged: report.isGenerating
                ? null
                : (v) => report.toggleTab(ReportTab.messages, v),
          ),
          SettingsCheckboxRow(
            key: const Key('report_tab_documents'),
            label: context.tr('Dokumenty'),
            hint: context.tr('lista dokumentów dodanych w okresie'),
            value: report.isSelected(ReportTab.documents),
            onChanged: report.isGenerating
                ? null
                : (v) => report.toggleTab(ReportTab.documents, v),
            showDivider: false,
          ),
          SectionHeader(title: context.tr('OKRES')),
          _DateRow(
            label: context.tr('Od'),
            value: _formatDay(report.fromDate),
            onTap: report.isGenerating ? null : () => _pickFrom(report),
          ),
          const SettingsDivider(),
          _DateRow(
            label: context.tr('Do'),
            value: _formatDay(report.toDate),
            onTap: report.isGenerating ? null : () => _pickTo(report),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              BrandTokens.gutter,
              BrandTokens.space8,
              BrandTokens.gutter,
              BrandTokens.space8,
            ),
            child: Text(
              summary,
              style: BrandText.s.copyWith(color: BrandTokens.muted),
            ),
          ),
          const SizedBox(height: BrandTokens.space24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: BrandTokens.gutter),
            child: FilledButton(
              key: const Key('report_download_pdf'),
              onPressed: report.canDownload ? () => _download(report) : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: BrandTokens.action,
                disabledBackgroundColor:
                    BrandTokens.action.withValues(alpha: 0.35),
                foregroundColor: BrandTokens.creamLight,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
              ),
              child: Text(
                context.tr('Udostępnij raport (PDF)'),
                style: BrandText.button.copyWith(
                  color: BrandTokens.creamLight,
                ),
              ),
            ),
          ),
          if (report.isGenerating && report.progressLabel != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                BrandTokens.gutter,
                BrandTokens.space12,
                BrandTokens.gutter,
                0,
              ),
              child: Text(
                report.progressLabel!,
                style: BrandText.s.copyWith(color: BrandTokens.muted),
              ),
            ),
          const SizedBox(height: BrandTokens.space32),
        ],
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _DateRow({
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BrandTokens.paper,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BrandTokens.gutter,
              vertical: BrandTokens.space12,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: BrandText.m.copyWith(
                      fontWeight: FontWeight.w600,
                      color: BrandTokens.ink,
                    ),
                  ),
                ),
                Text(
                  value,
                  style: BrandText.m.copyWith(color: BrandTokens.action),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: BrandTokens.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
