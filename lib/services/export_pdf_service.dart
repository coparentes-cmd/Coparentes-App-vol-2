import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/serializers/api_serializers.dart';
import '../l10n/app_strings.dart';
import '../models/models.dart';

/// Period presets for finance export UI (maps to from/to dates).
enum FinanceExportPeriod { month, quarter, year, custom }

/// Chapters for Settings → Raporty combined PDF (fixed print order).
enum CombinedReportChapter { calendar, finances, messages, documents }

/// Client-side finance PDF section / filter options (Stage 5f).
class FinancePdfOptions {
  final bool includeSummary;
  final bool includeByChild;
  final bool includeByCategory;
  final bool includeExpenseList;
  final bool includeCommentsAndDisputes;
  final bool includeReceiptPhotos;

  /// `null` = all children.
  final String? childId;
  final String? viewerUserId;
  final Map<String, String> childNames;

  /// expenseId → JPEG/PNG bytes; `null` value means fetch failed.
  final Map<String, Uint8List?> receiptImages;

  const FinancePdfOptions({
    this.includeSummary = true,
    this.includeByChild = true,
    this.includeByCategory = true,
    this.includeExpenseList = true,
    this.includeCommentsAndDisputes = true,
    this.includeReceiptPhotos = false,
    this.childId,
    this.viewerUserId,
    this.childNames = const {},
    this.receiptImages = const {},
  });

  FinancePdfOptions copyWith({
    bool? includeSummary,
    bool? includeByChild,
    bool? includeByCategory,
    bool? includeExpenseList,
    bool? includeCommentsAndDisputes,
    bool? includeReceiptPhotos,
    String? childId,
    bool clearChildId = false,
    String? viewerUserId,
    Map<String, String>? childNames,
    Map<String, Uint8List?>? receiptImages,
  }) {
    return FinancePdfOptions(
      includeSummary: includeSummary ?? this.includeSummary,
      includeByChild: includeByChild ?? this.includeByChild,
      includeByCategory: includeByCategory ?? this.includeByCategory,
      includeExpenseList: includeExpenseList ?? this.includeExpenseList,
      includeCommentsAndDisputes:
          includeCommentsAndDisputes ?? this.includeCommentsAndDisputes,
      includeReceiptPhotos: includeReceiptPhotos ?? this.includeReceiptPhotos,
      childId: clearChildId ? null : (childId ?? this.childId),
      viewerUserId: viewerUserId ?? this.viewerUserId,
      childNames: childNames ?? this.childNames,
      receiptImages: receiptImages ?? this.receiptImages,
    );
  }

  /// Sheet defaults (Kinga GO): all ON except receipt photos.
  static const FinancePdfOptions sheetDefaults = FinancePdfOptions();
}

/// Input for [ExportPdfService.buildCombinedReportPdf] (Stage R1).
class CombinedReportPdfInput {
  final String workspaceName;
  final DateTime fromDate;
  final DateTime toDate;
  final DateTime generatedAt;
  final List<CombinedReportChapter> chapters;
  final List<Map<String, dynamic>> calendarItems;
  final List<Map<String, dynamic>> financeItems;
  final List<Map<String, dynamic>> messageItems;
  final List<Map<String, dynamic>> documentItems;
  final Map<String, dynamic>? workspace;
  final FinancePdfOptions financeOptions;

  const CombinedReportPdfInput({
    required this.workspaceName,
    required this.fromDate,
    required this.toDate,
    required this.generatedAt,
    required this.chapters,
    this.calendarItems = const [],
    this.financeItems = const [],
    this.messageItems = const [],
    this.documentItems = const [],
    this.workspace,
    this.financeOptions = FinancePdfOptions.sheetDefaults,
  });
}

class ExportPdfService {
  static final _dateFormat = DateFormat('dd.MM.yyyy');
  static final _dateTimeFormat = DateFormat('dd.MM.yyyy HH:mm');
  static final _moneyFormat = NumberFormat('#,##0.00', 'pl_PL');

  /// Brand teal `#115A51` (PDF header / accents).
  static final PdfColor _brandTeal = PdfColor.fromInt(0xFF115A51);

  /// Ink `#1D1B17`.
  static final PdfColor _ink = PdfColor.fromInt(0xFF1D1B17);

  static pw.Font? _regularFont;
  static pw.Font? _boldFont;
  static pw.ThemeData? _theme;
  static pw.MemoryImage? _logoZnak;

  /// Maps a period preset to inclusive calendar from/to (local dates).
  static ({DateTime from, DateTime to}) rangeForPeriod(
    FinanceExportPeriod period, {
    DateTime? now,
    DateTime? customFrom,
    DateTime? customTo,
  }) {
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    switch (period) {
      case FinanceExportPeriod.month:
        return (from: DateTime(n.year, n.month, 1), to: today);
      case FinanceExportPeriod.quarter:
        final qStartMonth = ((n.month - 1) ~/ 3) * 3 + 1;
        return (from: DateTime(n.year, qStartMonth, 1), to: today);
      case FinanceExportPeriod.year:
        return (from: DateTime(n.year, 1, 1), to: today);
      case FinanceExportPeriod.custom:
        final from = customFrom ?? today.subtract(const Duration(days: 90));
        final to = customTo ?? today;
        return (
          from: DateTime(from.year, from.month, from.day),
          to: DateTime(to.year, to.month, to.day),
        );
    }
  }

  /// Downscale / JPEG-compress a receipt for PDF embed. Returns null if undecodable.
  static Uint8List? compressReceiptImage(
    Uint8List bytes, {
    int maxSide = 900,
    int quality = 70,
  }) {
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return null;
      img.Image resized = decoded;
      final longest = decoded.width > decoded.height ? decoded.width : decoded.height;
      if (longest > maxSide) {
        if (decoded.width >= decoded.height) {
          resized = img.copyResize(decoded, width: maxSide);
        } else {
          resized = img.copyResize(decoded, height: maxSide);
        }
      }
      return Uint8List.fromList(img.encodeJpg(resized, quality: quality));
    } catch (_) {
      return null;
    }
  }

  static Future<pw.ThemeData> _loadTheme() async {
    if (_theme != null) {
      return _theme!;
    }

    // Stage 5f: static Hanken for Polish diacritics in PDF (UI Theme unchanged).
    final regularData =
        await rootBundle.load('assets/fonts/HankenGrotesk-Regular.ttf');
    final boldData =
        await rootBundle.load('assets/fonts/HankenGrotesk-Bold.ttf');
    _regularFont = pw.Font.ttf(regularData);
    _boldFont = pw.Font.ttf(boldData);
    _theme = pw.ThemeData.withFont(
      base: _regularFont!,
      bold: _boldFont!,
    );
    return _theme!;
  }

  static Future<pw.MemoryImage> _loadLogoZnak() async {
    if (_logoZnak != null) {
      return _logoZnak!;
    }
    final data = await rootBundle.load('assets/branding/logo_znak.png');
    _logoZnak = pw.MemoryImage(data.buffer.asUint8List());
    return _logoZnak!;
  }

  /// Test helper: reset cached fonts between tests when needed.
  static void debugResetThemeCache() {
    _regularFont = null;
    _boldFont = null;
    _theme = null;
    _logoZnak = null;
  }

  static pw.TextStyle _textStyle({
    double fontSize = 12,
    bool bold = false,
    PdfColor? color,
  }) {
    return pw.TextStyle(
      font: bold ? _boldFont : _regularFont,
      fontSize: fontSize,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      color: color,
    );
  }

  /// Combined Settings → Raporty PDF. Does not alter [buildPdf] behaviour.
  static Future<Uint8List> buildCombinedReportPdf(
    CombinedReportPdfInput input, {
    String languageCode = 'pl',
  }) async {
    final theme = await _loadTheme();
    final logoZnak = await _loadLogoZnak();
    final chapterLabels = <CombinedReportChapter, String>{
      CombinedReportChapter.calendar: 'Kalendarz',
      CombinedReportChapter.finances: 'Finanse',
      CombinedReportChapter.messages: 'Czat',
      CombinedReportChapter.documents: 'Dokumenty',
    };

    final pdf = pw.Document(
      title: 'Coparentes – Raport',
      author: 'Coparentes',
    );

    pdf.addPage(
      pw.MultiPage(
        theme: theme,
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) {
          final widgets = <pw.Widget>[
            pw.Header(
              level: 0,
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Image(logoZnak, width: 40, height: 28),
                  pw.SizedBox(width: 10),
                  pw.Text(
                    'Coparentes',
                    style: _textStyle(
                      fontSize: 22,
                      bold: true,
                      color: _brandTeal,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              'Raport rodzinny',
              style: _textStyle(fontSize: 16, bold: true, color: _ink),
            ),
            pw.SizedBox(height: 12),
            _infoRow('Rodzina', input.workspaceName),
            _infoRow(
              'Okres',
              '${_formatDate(input.fromDate)} – ${_formatDate(input.toDate)}',
            ),
            _infoRow('Wygenerowano', _formatDateTime(input.generatedAt)),
            _infoRow(
              'Rozdziały',
              input.chapters.map((c) => chapterLabels[c]!).join(', '),
            ),
            pw.SizedBox(height: 20),
            pw.Divider(),
            pw.SizedBox(height: 12),
          ];

          for (final chapter in input.chapters) {
            widgets.add(
              pw.Text(
                chapterLabels[chapter]!,
                style: _textStyle(fontSize: 14, bold: true),
              ),
            );
            widgets.add(pw.SizedBox(height: 8));
            widgets.addAll(
              _buildCombinedChapter(
                chapter,
                input,
                languageCode,
              ),
            );
            widgets.add(pw.SizedBox(height: 16));
          }

          return widgets;
        },
        footer: (context) {
          return pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              'Strona ${context.pageNumber} / ${context.pagesCount}',
              style: _textStyle(fontSize: 9, color: PdfColors.grey600),
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  static List<pw.Widget> _buildCombinedChapter(
    CombinedReportChapter chapter,
    CombinedReportPdfInput input,
    String languageCode,
  ) {
    switch (chapter) {
      case CombinedReportChapter.calendar:
        if (input.calendarItems.isEmpty) {
          return [_emptyChapterNotice()];
        }
        return _buildCalendarSections(input.calendarItems, languageCode);
      case CombinedReportChapter.finances:
        if (input.financeItems.isEmpty) {
          return [_emptyChapterNotice()];
        }
        return _buildFinanceSectionsFiltered(
          input.financeItems,
          languageCode,
          input.financeOptions,
          workspace: input.workspace,
        );
      case CombinedReportChapter.messages:
        if (input.messageItems.isEmpty) {
          return [_emptyChapterNotice()];
        }
        return _buildMessageSections(
          input.messageItems,
          includeAttachmentNames: true,
        );
      case CombinedReportChapter.documents:
        if (input.documentItems.isEmpty) {
          return [_emptyChapterNotice()];
        }
        return _buildDocumentListSections(input.documentItems);
    }
  }

  static pw.Widget _emptyChapterNotice() {
    return pw.Text(
      'Brak danych w wybranym okresie.',
      style: _textStyle(color: PdfColors.grey700),
    );
  }

  static List<pw.Widget> _buildDocumentListSections(
    List<Map<String, dynamic>> items,
  ) {
    return items.map((item) {
      return _boxedItem(
        title: item['title'] as String? ?? 'Dokument',
        lines: [
          'Kategoria: ${item['category'] ?? '—'}',
          'Dziecko: ${item['childLabel'] ?? 'Wspólne'}',
          'Dodał(a): ${item['addedBy'] ?? '—'}',
          'Data dodania: ${_formatDate(_parseDate(item['createdAt']))}',
          'Plik: ${item['fileName'] ?? '—'}',
        ],
      );
    }).toList();
  }

  static Future<Uint8List> buildPdf(
    Map<String, dynamic> downloadResponse, {
    String languageCode = 'pl',
    FinancePdfOptions? financeOptions,
  }) async {
    final theme = await _loadTheme();
    final logoZnak = await _loadLogoZnak();
    final payload = Map<String, dynamic>.from(
      downloadResponse['payload'] as Map? ?? const {},
    );
    final type = payload['type'] as String? ?? 'messages';
    var items = (payload['items'] as List<dynamic>? ?? const [])
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
    final workspace = payload['workspace'] as Map<String, dynamic>?;
    final workspaceName =
        workspace?['name'] as String? ?? 'Rodzina Coparentes';

    final fromDate = _parseDate(payload['fromDate']);
    final toDate = _parseDate(payload['toDate']);
    final generatedAt = _parseDate(payload['generatedAt']) ?? DateTime.now();

    if (type == 'finances' && financeOptions?.childId != null) {
      final childId = financeOptions!.childId!;
      items = items.where((item) {
        final ids = (item['childIds'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList();
        // Empty childIds = „wszystkie dzieci” (same rule as FinanceProvider).
        return ids.isEmpty || ids.contains(childId);
      }).toList();
    }

    final pdf = pw.Document(
      title: 'Coparentes – ${_typeLabel(type, languageCode)}',
      author: 'Coparentes',
    );

    pdf.addPage(
      pw.MultiPage(
        theme: theme,
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Image(logoZnak, width: 40, height: 28),
                  pw.SizedBox(width: 10),
                  pw.Text(
                    'Coparentes',
                    style: _textStyle(
                      fontSize: 22,
                      bold: true,
                      color: _brandTeal,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              _typeLabel(type, languageCode),
              style: _textStyle(fontSize: 16, bold: true, color: _ink),
            ),
            pw.SizedBox(height: 12),
            _infoRow('Rodzina', workspaceName),
            _infoRow(
              'Okres',
              '${_formatDate(fromDate)} – ${_formatDate(toDate)}',
            ),
            _infoRow('Wygenerowano', _formatDateTime(generatedAt)),
            _infoRow('Liczba rekordów', '${items.length}'),
            if (type == 'finances' &&
                financeOptions?.childId != null &&
                financeOptions!.childNames[financeOptions.childId!] != null)
              _infoRow(
                'Dziecko',
                financeOptions.childNames[financeOptions.childId!]!,
              ),
            pw.SizedBox(height: 20),
            pw.Divider(),
            pw.SizedBox(height: 12),
            ..._buildItems(
              type,
              items,
              languageCode,
              financeOptions: financeOptions,
              workspace: workspace,
            ),
          ];
        },
        footer: (context) {
          return pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              'Strona ${context.pageNumber} / ${context.pagesCount}',
              style: _textStyle(fontSize: 9, color: PdfColors.grey600),
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  static String fileNameForJob(ExportJob job) {
    final stamp = DateFormat('yyyy-MM-dd').format(job.createdAt);
    return 'coparentes_${exportTypeToApi(job.type)}_$stamp.pdf';
  }

  static Map<String, dynamic> demoDownloadPayload(
    ExportJob job, {
    FinancePdfOptions? financeOptions,
  }) {
    final now = DateTime.now();
    return {
      'payload': {
        'type': exportTypeToApi(job.type),
        'fromDate': job.fromDate.toIso8601String(),
        'toDate': job.toDate.toIso8601String(),
        'generatedAt': now.toIso8601String(),
        'workspace': {
          'name': 'Rodzina Kowalska (demo)',
          'members': [
            {
              'id': 'user_demo_parent_a',
              'name': 'Anna Kowalska',
              'role': 'parentA',
            },
            {
              'id': 'user_demo_parent_b',
              'name': 'Marek Kowalski',
              'role': 'parentB',
            },
          ],
          'children': [
            {'id': 'child_demo_zosia', 'name': 'Zosia'},
            {'id': 'child_demo_tomek', 'name': 'Tomek'},
          ],
        },
        'items': _demoItems(job.type, job.fromDate, job.toDate),
      },
    };
  }

  static List<Map<String, dynamic>> _demoItems(
    ExportType type,
    DateTime from,
    DateTime to,
  ) {
    switch (type) {
      case ExportType.messages:
        return [
          {
            'recordType': 'messageThread',
            'subject': 'Szkoła',
            'category': 'school',
            'messages': [
              {
                'senderName': 'Anna Kowalska',
                'content': 'Przypomnienie o zebraniu w piątek o 18:00.',
                'sentAt': to.toIso8601String(),
              },
              {
                'senderName': 'Marek Kowalski',
                'content': 'Potwierdzam, będę.',
                'sentAt': to.toIso8601String(),
              },
            ],
          },
        ];
      case ExportType.calendar:
        return [
          {
            'recordType': 'calendarEvent',
            'title': 'Zebranie w szkole',
            'startDate': to.toIso8601String(),
            'location': 'Szkoła Podstawowa nr 12',
          },
          {
            'recordType': 'custodySlot',
            'date': from.toIso8601String(),
            'custodian': 'parentA',
            'handoverTime': '17:00',
          },
        ];
      case ExportType.finances:
        return [
          {
            'recordType': 'expense',
            'id': 'exp_demo_books',
            'title': 'Książki szkolne — ąćęłńóśźż',
            'amount': 128.50,
            'currency': 'PLN',
            'category': 'Szkoła',
            'childIds': ['child_demo_zosia'],
            'paidBy': 'user_demo_parent_a',
            'date': to.toIso8601String(),
            'status': 'accepted',
            'note': 'Zakup w księgarni „Żółć”.',
            'hasReceipt': true,
          },
          {
            'recordType': 'expense',
            'id': 'exp_demo_sport',
            'title': 'Basen — karnet',
            'amount': 90.00,
            'currency': 'PLN',
            'category': 'Zajęcia',
            'childIds': ['child_demo_tomek'],
            'paidBy': 'user_demo_parent_b',
            'date': from.toIso8601String(),
            'status': 'disputed',
            'note': 'Kwota sporna — proszę o fakturę.',
            'hasReceipt': false,
          },
          {
            'recordType': 'expense',
            'id': 'exp_demo_food',
            'title': 'Obiad szkolny',
            'amount': 45.00,
            'currency': 'PLN',
            'category': 'Jedzenie',
            'childIds': ['child_demo_zosia', 'child_demo_tomek'],
            'paidBy': 'user_demo_parent_a',
            'date': to.toIso8601String(),
            'status': 'settled',
            'hasReceipt': true,
          },
        ];
      case ExportType.fullPack:
        return [
          ..._demoItems(ExportType.messages, from, to),
          ..._demoItems(ExportType.calendar, from, to),
          ..._demoItems(ExportType.finances, from, to),
        ];
    }
  }

  static List<pw.Widget> _buildItems(
    String type,
    List<Map<String, dynamic>> items,
    String languageCode, {
    FinancePdfOptions? financeOptions,
    Map<String, dynamic>? workspace,
  }) {
    if (items.isEmpty) {
      return [
        pw.Text(
          'Brak danych w wybranym okresie.',
          style: _textStyle(color: PdfColors.grey700),
        ),
      ];
    }

    if (type == 'messages') {
      return _buildMessageSections(items);
    }
    if (type == 'calendar') {
      return _buildCalendarSections(items, languageCode);
    }
    if (type == 'finances') {
      if (financeOptions != null) {
        return _buildFinanceSectionsFiltered(
          items,
          languageCode,
          financeOptions,
          workspace: workspace,
        );
      }
      return _buildFinanceSections(items, languageCode);
    }
    if (type == 'fullPack') {
      final messages = items
          .where((item) =>
              item['recordType'] == 'messageThread' ||
              item.containsKey('messages'))
          .toList();
      final calendar = items.where((item) {
        final recordType = item['recordType'] as String?;
        return recordType == 'custodySlot' ||
            recordType == 'calendarEvent' ||
            recordType == 'swapRequest';
      }).toList();
      final finances = items
          .where((item) =>
              item['recordType'] == 'expense' || item.containsKey('amount'))
          .toList();

      return [
        pw.Text(
          'Wiadomości',
          style: _textStyle(fontSize: 14, bold: true),
        ),
        pw.SizedBox(height: 8),
        ..._buildMessageSections(messages.isEmpty ? items : messages),
        pw.SizedBox(height: 16),
        pw.Text(
          'Kalendarz',
          style: _textStyle(fontSize: 14, bold: true),
        ),
        pw.SizedBox(height: 8),
        ..._buildCalendarSections(calendar, languageCode),
        pw.SizedBox(height: 16),
        pw.Text(
          'Finanse',
          style: _textStyle(fontSize: 14, bold: true),
        ),
        pw.SizedBox(height: 8),
        ..._buildFinanceSections(finances, languageCode),
      ];
    }

    return items.map(_genericItem).toList();
  }

  static List<pw.Widget> _buildFinanceSectionsFiltered(
    List<Map<String, dynamic>> items,
    String languageCode,
    FinancePdfOptions options, {
    Map<String, dynamic>? workspace,
  }) {
    if (items.isEmpty) {
      return [
        pw.Text(
          'Brak wydatków w wybranym okresie.',
          style: _textStyle(color: PdfColors.grey700),
        ),
      ];
    }

    final widgets = <pw.Widget>[];
    final childNames = Map<String, String>.from(options.childNames);
    if (childNames.isEmpty && workspace != null) {
      for (final c in (workspace['children'] as List<dynamic>? ?? const [])) {
        final map = Map<String, dynamic>.from(c as Map);
        final id = map['id']?.toString();
        final name = map['name']?.toString();
        if (id != null && name != null) childNames[id] = name;
      }
    }

    if (options.includeSummary) {
      widgets.addAll(_financeSummarySection(items, options, languageCode));
      widgets.add(pw.SizedBox(height: 14));
    }
    if (options.includeByChild) {
      widgets.addAll(_financeByChildSection(items, childNames));
      widgets.add(pw.SizedBox(height: 14));
    }
    if (options.includeByCategory) {
      widgets.addAll(_financeByCategorySection(items));
      widgets.add(pw.SizedBox(height: 14));
    }
    if (options.includeExpenseList) {
      widgets.add(
        pw.Text('Lista wydatków', style: _textStyle(fontSize: 14, bold: true)),
      );
      widgets.add(pw.SizedBox(height: 8));
      widgets.addAll(_buildFinanceSections(items, languageCode));
      widgets.add(pw.SizedBox(height: 14));
    }
    if (options.includeCommentsAndDisputes) {
      widgets.addAll(_financeCommentsSection(items, languageCode));
      widgets.add(pw.SizedBox(height: 14));
    }
    if (options.includeReceiptPhotos) {
      widgets.addAll(_financeReceiptsSection(items, options));
    }

    if (widgets.isEmpty) {
      return [
        pw.Text(
          'Nie wybrano żadnej sekcji eksportu.',
          style: _textStyle(color: PdfColors.grey700),
        ),
      ];
    }
    return widgets;
  }

  static bool _countsTowardBalance(String? status) {
    return status == 'accepted' || status == 'settled';
  }

  static double _asAmount(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _formatMoney(num amount, String currency) {
    final body = _moneyFormat.format(amount);
    return currency == 'PLN' ? '$body zł' : '$body $currency';
  }

  static List<pw.Widget> _financeSummarySection(
    List<Map<String, dynamic>> items,
    FinancePdfOptions options,
    String languageCode,
  ) {
    var total = 0.0;
    var counting = 0;
    var signed = 0.0;
    final viewer = options.viewerUserId?.trim();
    for (final item in items) {
      final status = item['status'] as String?;
      final amount = _asAmount(item['amount']);
      if (_countsTowardBalance(status)) {
        counting++;
        total += amount;
        if (viewer != null && viewer.isNotEmpty) {
          final paidBy = item['paidBy']?.toString().trim() ?? '';
          signed += paidBy == viewer ? amount : -amount;
        }
      }
    }
    total = (total * 100).round() / 100;
    signed = (signed * 100).round() / 100;
    final currency = items.isNotEmpty
        ? (items.first['currency'] as String? ?? 'PLN')
        : 'PLN';

    final lines = <String>[
      'Liczba wydatków (zaakceptowane + oddane): $counting',
      'Suma: ${_formatMoney(total, currency)}',
    ];
    if (viewer != null && viewer.isNotEmpty) {
      if (signed.abs() < 0.01) {
        lines.add('Saldo: jesteście rozliczeni');
      } else if (signed > 0) {
        lines.add('Saldo: +${_formatMoney(signed, currency)} (do odebrania)');
      } else {
        lines.add('Saldo: ${_formatMoney(signed, currency)} (do oddania)');
      }
    }

    return [
      pw.Text('Podsumowanie i saldo',
          style: _textStyle(fontSize: 14, bold: true)),
      pw.SizedBox(height: 8),
      ...lines.map(
        (line) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 2),
          child: pw.Text(line, style: _textStyle(fontSize: 11)),
        ),
      ),
    ];
  }

  static List<pw.Widget> _financeByChildSection(
    List<Map<String, dynamic>> items,
    Map<String, String> childNames,
  ) {
    final totals = <String, double>{};
    for (final item in items) {
      if (!_countsTowardBalance(item['status'] as String?)) continue;
      final ids = (item['childIds'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList();
      final key = ids.length == 1 ? ids.first : '__all__';
      totals[key] =
          (((totals[key] ?? 0) + _asAmount(item['amount'])) * 100).round() /
              100;
    }

    final rows = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return [
      pw.Text('Podział na dzieci', style: _textStyle(fontSize: 14, bold: true)),
      pw.SizedBox(height: 8),
      if (rows.isEmpty)
        pw.Text('Brak danych.', style: _textStyle(color: PdfColors.grey700))
      else
        ...rows.map((e) {
          final label = e.key == '__all__'
              ? 'Wszystkie / kilka'
              : (childNames[e.key] ?? e.key);
          return pw.Text(
            '$label — ${_formatMoney(e.value, 'PLN')}',
            style: _textStyle(fontSize: 11),
          );
        }),
    ];
  }

  static List<pw.Widget> _financeByCategorySection(
    List<Map<String, dynamic>> items,
  ) {
    final totals = <String, double>{};
    for (final item in items) {
      if (!_countsTowardBalance(item['status'] as String?)) continue;
      final cat = item['category'] as String? ?? 'Inne';
      totals[cat] =
          (((totals[cat] ?? 0) + _asAmount(item['amount'])) * 100).round() /
              100;
    }
    final rows = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final sum = rows.fold<double>(0, (a, e) => a + e.value);

    return [
      pw.Text('Podział na kategorie',
          style: _textStyle(fontSize: 14, bold: true)),
      pw.SizedBox(height: 8),
      if (rows.isEmpty)
        pw.Text('Brak danych.', style: _textStyle(color: PdfColors.grey700))
      else
        ...rows.map((e) {
          final pct = sum <= 0 ? 0 : ((e.value / sum) * 1000).round() / 10;
          return pw.Text(
            '${e.key} — ${_formatMoney(e.value, 'PLN')} ($pct%)',
            style: _textStyle(fontSize: 11),
          );
        }),
    ];
  }

  static List<pw.Widget> _financeCommentsSection(
    List<Map<String, dynamic>> items,
    String languageCode,
  ) {
    final relevant = items.where((item) {
      final note = (item['note'] as String?)?.trim() ?? '';
      final status = item['status'] as String?;
      return note.isNotEmpty || status == 'disputed';
    }).toList();

    return [
      pw.Text('Komentarze i sporne',
          style: _textStyle(fontSize: 14, bold: true)),
      pw.SizedBox(height: 8),
      if (relevant.isEmpty)
        pw.Text(
          'Brak komentarzy i spornych wydatków.',
          style: _textStyle(color: PdfColors.grey700),
        )
      else
        ...relevant.map((item) {
          final note = (item['note'] as String?)?.trim();
          return _boxedItem(
            title: item['title'] as String? ?? 'Wydatek',
            lines: [
              '${AppStrings.translate(languageCode, 'Status')}: ${_statusLabel(item['status'] as String?, languageCode)}',
              if (note != null && note.isNotEmpty) 'Komentarz: $note',
            ],
          );
        }),
    ];
  }

  static List<pw.Widget> _financeReceiptsSection(
    List<Map<String, dynamic>> items,
    FinancePdfOptions options,
  ) {
    final withFlag = items.where((item) => item['hasReceipt'] == true).toList();
    return [
      pw.Text('Zdjęcia paragonów', style: _textStyle(fontSize: 14, bold: true)),
      pw.SizedBox(height: 8),
      if (withFlag.isEmpty)
        pw.Text(
          'Brak wydatków z paragonami w wybranym okresie.',
          style: _textStyle(color: PdfColors.grey700),
        )
      else
        ...withFlag.map((item) {
          final id = item['id']?.toString() ?? '';
          final title = item['title'] as String? ?? 'Wydatek';
          final bytes = options.receiptImages[id];
          if (bytes == null) {
            return pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 10),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(title, style: _textStyle(bold: true, fontSize: 11)),
                  pw.Text(
                    'paragon niedostępny',
                    style: _textStyle(fontSize: 10, color: PdfColors.grey700),
                  ),
                ],
              ),
            );
          }
          return pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 12),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(title, style: _textStyle(bold: true, fontSize: 11)),
                pw.SizedBox(height: 6),
                pw.Image(
                  pw.MemoryImage(bytes),
                  height: 180,
                  fit: pw.BoxFit.contain,
                ),
              ],
            ),
          );
        }),
    ];
  }

  static List<pw.Widget> _buildMessageSections(
    List<Map<String, dynamic>> items, {
    bool includeAttachmentNames = false,
  }) {
    final widgets = <pw.Widget>[];

    for (final item in items) {
      if (item.containsKey('messages')) {
        widgets.add(
          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 12),
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  item['subject'] as String? ?? 'Wątek',
                  style: _textStyle(bold: true),
                ),
                if (item['category'] != null)
                  pw.Text(
                    'Kategoria: ${item['category']}',
                    style: _textStyle(fontSize: 10, color: PdfColors.grey700),
                  ),
                pw.SizedBox(height: 8),
                ...((item['messages'] as List<dynamic>? ?? const [])
                    .map(
                      (message) => _messageLine(
                        message as Map,
                        includeAttachmentNames: includeAttachmentNames,
                      ),
                    )
                    .toList()),
              ],
            ),
          ),
        );
      } else {
        widgets.add(_genericItem(item));
      }
    }

    return widgets;
  }

  static pw.Widget _messageLine(
    Map message, {
    bool includeAttachmentNames = false,
  }) {
    final sentAt = _parseDate(message['sentAt']);
    final attachments =
        message['attachments'] as List<dynamic>? ?? const [];
    String? attachmentLine;
    if (attachments.isNotEmpty) {
      if (includeAttachmentNames) {
        final names = attachments
            .map((a) {
              if (a is Map) return a['name']?.toString() ?? '';
              return '';
            })
            .where((n) => n.isNotEmpty)
            .join(', ');
        attachmentLine = names.isEmpty
            ? 'Załączniki: ${attachments.length}'
            : 'Załączniki: $names';
      } else {
        attachmentLine = 'Załączniki: ${attachments.length}';
      }
    }
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            '${message['senderName'] ?? 'Nadawca'} • ${_formatDateTime(sentAt)}',
            style: _textStyle(
              fontSize: 10,
              bold: true,
              color: PdfColors.blue800,
            ),
          ),
          pw.Text(
            message['content'] as String? ?? '',
            style: _textStyle(fontSize: 10),
          ),
          if (attachmentLine != null)
            pw.Text(
              attachmentLine,
              style: _textStyle(fontSize: 9, color: PdfColors.grey700),
            ),
        ],
      ),
    );
  }

  static List<pw.Widget> _buildCalendarSections(
    List<Map<String, dynamic>> items,
    String languageCode,
  ) {
    if (items.isEmpty) {
      return [
        pw.Text(
          'Brak wpisów kalendarza.',
          style: _textStyle(color: PdfColors.grey700),
        ),
      ];
    }

    return items.map((item) {
      final recordType = item['recordType'] as String? ?? 'calendarEvent';
      switch (recordType) {
        case 'custodySlot':
          return _boxedItem(
            title: 'Opieka – ${_formatDate(_parseDate(item['date']))}',
            lines: [
              '${AppStrings.translate(languageCode, 'Opiekun')}: ${_custodianLabel(item['custodian'] as String?, languageCode)}',
              if (item['handoverTime'] != null)
                'Przekazanie: ${item['handoverTime']}',
              if (item['handoverLocation'] != null)
                'Miejsce: ${item['handoverLocation']}',
            ],
          );
        case 'swapRequest':
          return _boxedItem(
            title: 'Prośba o zamianę terminu',
            lines: [
              'Od: ${item['requesterName'] ?? 'Rodzic'}',
              'Data oryginalna: ${_formatDate(_parseDate(item['originalDate']))}',
              'Data proponowana: ${_formatDate(_parseDate(item['proposedDate']))}',
              '${AppStrings.translate(languageCode, 'Status')}: ${_statusLabel(item['status'] as String?, languageCode)}',
              if (item['reason'] != null) 'Powód: ${item['reason']}',
            ],
          );
        default:
          return _boxedItem(
            title: item['title'] as String? ?? 'Wydarzenie',
            lines: [
              'Początek: ${_formatDateTime(_parseDate(item['startDate']))}',
              if (item['endDate'] != null)
                'Koniec: ${_formatDateTime(_parseDate(item['endDate']))}',
              if (item['location'] != null) 'Miejsce: ${item['location']}',
              if (item['description'] != null) 'Opis: ${item['description']}',
            ],
          );
      }
    }).toList();
  }

  static List<pw.Widget> _buildFinanceSections(
    List<Map<String, dynamic>> items,
    String languageCode,
  ) {
    if (items.isEmpty) {
      return [
        pw.Text(
          'Brak wydatków.',
          style: _textStyle(color: PdfColors.grey700),
        ),
      ];
    }

    return [
      pw.TableHelper.fromTextArray(
        headers: ['Data', 'Tytuł', 'Kwota', 'Kategoria', 'Status'],
        headerStyle: _textStyle(bold: true, fontSize: 10),
        cellStyle: _textStyle(fontSize: 10),
        data: items.map((item) {
          final amount = item['amount'];
          final currency = item['currency'] as String? ?? 'PLN';
          return [
            _formatDate(_parseDate(item['date'])),
            item['title'] as String? ?? '—',
            amount == null ? '—' : '${amount.toString()} $currency',
            item['category'] as String? ?? '—',
            _statusLabel(item['status'] as String?, languageCode),
          ];
        }).toList(),
        border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      ),
    ];
  }

  static pw.Widget _boxedItem({
    required String title,
    required List<String> lines,
  }) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: _textStyle(bold: true)),
          ...lines.map(
            (line) => pw.Padding(
              padding: const pw.EdgeInsets.only(top: 2),
              child: pw.Text(line, style: _textStyle(fontSize: 10)),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _genericItem(Map<String, dynamic> item) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Text(item.toString(), style: _textStyle(fontSize: 10)),
    );
  }

  static pw.Widget _infoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.RichText(
        text: pw.TextSpan(
          children: [
            pw.TextSpan(
              text: '$label: ',
              style: _textStyle(bold: true),
            ),
            pw.TextSpan(text: value, style: _textStyle()),
          ],
        ),
      ),
    );
  }

  static String _typeLabel(String type, String languageCode) {
    final polish = switch (type) {
      'messages' => 'Eksport wiadomości',
      'calendar' => 'Eksport kalendarza',
      'finances' => 'Eksport finansów',
      'fullPack' => 'Pełny pakiet',
      _ => 'Eksport',
    };
    return AppStrings.translate(languageCode, polish);
  }

  static String _custodianLabel(String? value, String languageCode) {
    final polish = switch (value) {
      'parentA' => 'Rodzic A',
      'parentB' => 'Rodzic B',
      _ => value ?? '—',
    };
    return AppStrings.translate(languageCode, polish);
  }

  static String _statusLabel(String? value, String languageCode) {
    final polish = switch (value) {
      'approved' => 'Zatwierdzony',
      'accepted' => 'Zaakceptowany',
      'pending' => 'Oczekujący',
      'rejected' => 'Odrzucony',
      'disputed' => 'Sporny',
      'settled' => 'Oddane',
      'completed' => 'Gotowy',
      _ => value ?? '—',
    };
    return AppStrings.translate(languageCode, polish);
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is DateTime) {
      return value;
    }
    return DateTime.tryParse(value.toString());
  }

  static String _formatDate(DateTime? value) {
    if (value == null) {
      return '—';
    }
    return _dateFormat.format(value.toLocal());
  }

  static String _formatDateTime(DateTime? value) {
    if (value == null) {
      return '—';
    }
    return _dateTimeFormat.format(value.toLocal());
  }
}
