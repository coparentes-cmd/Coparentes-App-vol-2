import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/serializers/finance_serializers.dart';
import '../models/models.dart';
import '../services/export_pdf_service.dart';
import '../utils/share_pdf_file.dart';
import 'app_provider.dart';
import 'calendar_provider.dart';
import 'documents_provider.dart';
import 'finance_provider.dart';
import 'messaging_provider.dart';

/// Tabs that can be included in the combined Settings → Raporty PDF.
enum ReportTab { calendar, finances, messages, documents }

/// Inclusive calendar-day range helper (pure).
bool reportDayInRange(DateTime day, DateTime from, DateTime to) {
  final d = DateTime(day.year, day.month, day.day);
  final f = DateTime(from.year, from.month, from.day);
  final t = DateTime(to.year, to.month, to.day);
  return !d.isBefore(f) && !d.isAfter(t);
}

DateTimeRange defaultReportRange([DateTime? now]) {
  final n = now ?? DateTime.now();
  final from = DateTime(n.year, n.month, 1);
  final to = DateTime(n.year, n.month + 1, 0);
  return DateTimeRange(start: from, end: to);
}

List<CalendarEvent> calendarEventsInRange(
  List<CalendarEvent> events,
  DateTime from,
  DateTime to,
) {
  return events
      .where(
        (e) => e.deletedAt == null && reportDayInRange(e.startDate, from, to),
      )
      .toList(growable: false);
}

List<CustodySlot> custodySlotsInRange(
  List<CustodySlot> slots,
  DateTime from,
  DateTime to,
) {
  return slots
      .where((s) => reportDayInRange(s.date, from, to))
      .toList(growable: false);
}

List<Expense> expensesInRange(
  List<Expense> expenses,
  DateTime from,
  DateTime to,
) {
  return expenses
      .where((e) => reportDayInRange(e.date, from, to))
      .toList(growable: false);
}

List<Message> messagesInRange(
  List<MessageThread> threads,
  DateTime from,
  DateTime to,
) {
  final out = <Message>[];
  for (final thread in threads) {
    for (final message in thread.messages) {
      if (reportDayInRange(message.sentAt, from, to)) {
        out.add(message);
      }
    }
  }
  return out;
}

List<FamilyDocument> documentsInRange(
  List<FamilyDocument> documents,
  DateTime from,
  DateTime to,
) {
  return documents
      .where((d) => reportDayInRange(d.createdAt, from, to))
      .toList(growable: false);
}

String reportPeriodSummary(DateTime from, DateTime to, {String locale = 'pl'}) {
  // Numeric format avoids initializeDateFormatting requirement in tests/widgets.
  final sameMonth = from.year == to.year && from.month == to.month;
  String d(DateTime x) =>
      '${x.day.toString().padLeft(2, '0')}.${x.month.toString().padLeft(2, '0')}.${x.year}';
  if (sameMonth) {
    return '${from.day}–${to.day}.${from.month.toString().padLeft(2, '0')}.${from.year}';
  }
  return '${d(from)} – ${d(to)}';
}

CombinedReportChapter reportTabToChapter(ReportTab tab) {
  return switch (tab) {
    ReportTab.calendar => CombinedReportChapter.calendar,
    ReportTab.finances => CombinedReportChapter.finances,
    ReportTab.messages => CombinedReportChapter.messages,
    ReportTab.documents => CombinedReportChapter.documents,
  };
}

List<Map<String, dynamic>> calendarItemsForPdf({
  required List<CalendarEvent> events,
  required List<CustodySlot> slots,
}) {
  final items = <Map<String, dynamic>>[];
  for (final slot in slots) {
    items.add({
      'recordType': 'custodySlot',
      'id': slot.id,
      'date': slot.date.toIso8601String(),
      'custodian': slot.custodian == UserRole.parentA ? 'parentA' : 'parentB',
      'handoverTime': slot.handoverTime,
      'handoverLocation': slot.handoverLocation,
    });
  }
  for (final event in events) {
    items.add({
      'recordType': 'calendarEvent',
      'id': event.id,
      'title': event.title,
      'startDate': event.startDate.toIso8601String(),
      'location': event.location,
      'description': event.description,
    });
  }
  return items;
}

List<Map<String, dynamic>> financeItemsForPdf(List<Expense> expenses) {
  return expenses
      .map(
        (e) => <String, dynamic>{
          'recordType': 'expense',
          'id': e.id,
          'title': e.title,
          'amount': e.amount,
          'currency': e.currency,
          'category': e.category,
          'childIds': e.childIds,
          'paidBy': e.paidBy,
          'date': e.date.toIso8601String(),
          'status': expenseStatusToApi(e.status),
          'note': e.note,
          'hasReceipt': e.hasReceipt,
        },
      )
      .toList(growable: false);
}

List<Map<String, dynamic>> messageItemsForPdf(
  List<MessageThread> threads,
  DateTime from,
  DateTime to,
) {
  final items = <Map<String, dynamic>>[];
  for (final thread in threads) {
    final msgs = thread.messages
        .where((m) => reportDayInRange(m.sentAt, from, to))
        .map(
          (m) => <String, dynamic>{
            'id': m.id,
            'senderName': m.senderName,
            'content': m.content,
            'sentAt': m.sentAt.toIso8601String(),
            'attachments': m.attachments
                .map(
                  (a) => {
                    'id': a.id,
                    'name': a.name,
                    'type': a.type,
                    'sizeBytes': a.sizeBytes,
                  },
                )
                .toList(),
          },
        )
        .toList();
    if (msgs.isEmpty) continue;
    items.add({
      'recordType': 'messageThread',
      'id': thread.id,
      'subject': thread.subject,
      'category': thread.category,
      'messages': msgs,
    });
  }
  return items;
}

List<Map<String, dynamic>> documentItemsForPdf(
  List<FamilyDocument> documents, {
  required Map<String, String> memberNamesById,
}) {
  return documents.map((d) {
    final childLabel = (d.childName != null && d.childName!.trim().isNotEmpty)
        ? d.childName!
        : (d.childId == null || d.childId!.isEmpty)
            ? 'Wspólne'
            : d.childId!;
    final addedBy = d.uploadedById == null
        ? '—'
        : (memberNamesById[d.uploadedById!] ?? d.uploadedById!);
    return <String, dynamic>{
      'id': d.id,
      'title': d.title,
      'category': d.category,
      'childLabel': childLabel,
      'addedBy': addedBy,
      'createdAt': d.createdAt.toIso8601String(),
      'fileName': d.fileName ?? '—',
    };
  }).toList(growable: false);
}

/// Collected chapter data for PDF + parity tests.
class ReportCollectResult {
  final CombinedReportPdfInput pdfInput;
  final List<String> calendarEventIds;
  final List<String> custodySlotIds;
  final List<String> expenseIds;
  final List<String> messageIds;
  final List<String> documentIds;
  final List<Expense> expenses;

  const ReportCollectResult({
    required this.pdfInput,
    required this.calendarEventIds,
    required this.custodySlotIds,
    required this.expenseIds,
    required this.messageIds,
    required this.documentIds,
    required this.expenses,
  });
}

class ReportProvider extends ChangeNotifier {
  /// Empty until the parent ticks chapters (CTA stays disabled).
  final Set<ReportTab> _selected = {};

  late DateTime _from;
  late DateTime _to;
  bool _generating = false;
  String? _progressLabel;
  String? _error;

  ReportProvider({DateTime? from, DateTime? to}) {
    final range = defaultReportRange();
    _from = from ?? range.start;
    _to = to ?? range.end;
  }

  Set<ReportTab> get selectedTabs => Set.unmodifiable(_selected);
  DateTime get fromDate => _from;
  DateTime get toDate => _to;
  bool get isGenerating => _generating;
  String? get progressLabel => _progressLabel;
  String? get error => _error;
  bool get canDownload => _selected.isNotEmpty && !_generating;

  bool isSelected(ReportTab tab) => _selected.contains(tab);

  void toggleTab(ReportTab tab, bool value) {
    if (value) {
      _selected.add(tab);
    } else {
      _selected.remove(tab);
    }
    notifyListeners();
  }

  void setFromDate(DateTime value) {
    final day = DateTime(value.year, value.month, value.day);
    _from = day;
    if (_to.isBefore(_from)) {
      _to = _from;
    }
    notifyListeners();
  }

  void setToDate(DateTime value) {
    final day = DateTime(value.year, value.month, value.day);
    if (day.isBefore(_from)) {
      _to = _from;
    } else {
      _to = day;
    }
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  ReportCollectResult collectData({
    required CalendarProvider calendar,
    required FinanceProvider finance,
    required MessagingProvider messaging,
    required DocumentsProvider documents,
    required AppProvider app,
    Set<ReportTab>? tabs,
  }) {
    final chosen = tabs ?? _selected;
    final events = calendarEventsInRange(calendar.events, _from, _to);
    final slots = custodySlotsInRange(calendar.custodySlots, _from, _to);
    final expenses = expensesInRange(finance.expenses, _from, _to);
    final docs = documentsInRange(documents.documents, _from, _to);
    final memberNames = <String, String>{
      for (final m in app.currentWorkspace?.members ?? const <AppUser>[])
        m.id: m.name,
    };

    final ordered = <ReportTab>[
      if (chosen.contains(ReportTab.calendar)) ReportTab.calendar,
      if (chosen.contains(ReportTab.finances)) ReportTab.finances,
      if (chosen.contains(ReportTab.messages)) ReportTab.messages,
      if (chosen.contains(ReportTab.documents)) ReportTab.documents,
    ];

    final childNames = <String, String>{
      for (final c in app.currentWorkspace?.children ?? const []) c.id: c.name,
    };

    final pdfInput = CombinedReportPdfInput(
      workspaceName: app.currentWorkspace?.name ?? 'Rodzina Coparentes',
      fromDate: _from,
      toDate: _to,
      generatedAt: DateTime.now(),
      chapters: ordered.map(reportTabToChapter).toList(),
      calendarItems: calendarItemsForPdf(events: events, slots: slots),
      financeItems: financeItemsForPdf(expenses),
      messageItems: messageItemsForPdf(messaging.threads, _from, _to),
      documentItems: documentItemsForPdf(docs, memberNamesById: memberNames),
      workspace: {
        'name': app.currentWorkspace?.name ?? 'Rodzina Coparentes',
        'members': (app.currentWorkspace?.members ?? const <AppUser>[])
            .map(
              (m) => {
                'id': m.id,
                'name': m.name,
                'role': m.role.name,
              },
            )
            .toList(),
        'children': (app.currentWorkspace?.children ?? const [])
            .map((c) => {'id': c.id, 'name': c.name})
            .toList(),
      },
      financeOptions: FinancePdfOptions.sheetDefaults.copyWith(
        viewerUserId: app.currentUser?.id,
        childNames: childNames,
      ),
    );

    return ReportCollectResult(
      pdfInput: pdfInput,
      calendarEventIds: events.map((e) => e.id).toList(),
      custodySlotIds: slots.map((s) => s.id).toList(),
      expenseIds: expenses.map((e) => e.id).toList(),
      messageIds:
          messagesInRange(messaging.threads, _from, _to).map((m) => m.id).toList(),
      documentIds: docs.map((d) => d.id).toList(),
      expenses: expenses,
    );
  }

  /// Builds the combined PDF and opens the system share sheet (web: download).
  Future<SharePdfOutcome?> generateAndShare({
    required CalendarProvider calendar,
    required FinanceProvider finance,
    required MessagingProvider messaging,
    required DocumentsProvider documents,
    required AppProvider app,
    String languageCode = 'pl',
  }) async {
    if (!canDownload) {
      _error = 'Wybierz co najmniej jedną zakładkę.';
      notifyListeners();
      return null;
    }

    _generating = true;
    _error = null;
    _progressLabel = null;
    notifyListeners();

    try {
      final data = collectData(
        calendar: calendar,
        finance: finance,
        messaging: messaging,
        documents: documents,
        app: app,
      );

      for (final chapter in data.pdfInput.chapters) {
        _progressLabel = switch (chapter) {
          CombinedReportChapter.calendar => 'Kalendarz…',
          CombinedReportChapter.finances => 'Finanse…',
          CombinedReportChapter.messages => 'Czat…',
          CombinedReportChapter.documents => 'Dokumenty…',
        };
        notifyListeners();
        await Future<void>.delayed(const Duration(milliseconds: 40));
      }

      final bytes = await ExportPdfService.buildCombinedReportPdf(
        data.pdfInput,
        languageCode: languageCode,
      );
      final stamp = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final outcome = await sharePdfFile(
        fileName: 'coparentes_raport_$stamp.pdf',
        mimeType: 'application/pdf',
        bytes: bytes,
        subject: 'Coparentes — raport',
      );
      _progressLabel = null;
      _generating = false;
      notifyListeners();
      return outcome;
    } catch (error) {
      _error = 'Nie udało się udostępnić PDF: $error';
      _progressLabel = null;
      _generating = false;
      notifyListeners();
      return null;
    }
  }
}
