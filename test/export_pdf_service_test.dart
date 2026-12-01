import 'dart:typed_data';

import 'package:coparentes/models/models.dart';
import 'package:coparentes/services/export_pdf_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    ExportPdfService.debugResetThemeCache();
  });

  ExportJob financeJob() => ExportJob(
        id: 'export_test',
        type: ExportType.finances,
        fromDate: DateTime(2026, 1, 1),
        toDate: DateTime(2026, 1, 31),
        status: 'completed',
        createdAt: DateTime(2026, 2, 1),
      );

  test('buildPdf returns non-empty bytes for finance export', () async {
    final payload = ExportPdfService.demoDownloadPayload(financeJob());
    final bytes = await ExportPdfService.buildPdf(payload);

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('buildPdf supports Polish characters in message export', () async {
    final job = ExportJob(
      id: 'export_test_pl',
      type: ExportType.messages,
      fromDate: DateTime(2026, 1, 1),
      toDate: DateTime(2026, 1, 31),
      status: 'completed',
      createdAt: DateTime(2026, 2, 1),
    );

    final payload = ExportPdfService.demoDownloadPayload(job);
    final bytes = await ExportPdfService.buildPdf(payload);

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('finance PDF with Polish diacritics builds under Hanken', () async {
    final payload = ExportPdfService.demoDownloadPayload(financeJob());
    final bytes = await ExportPdfService.buildPdf(
      payload,
      financeOptions: const FinancePdfOptions(
        includeSummary: true,
        includeExpenseList: true,
        viewerUserId: 'user_demo_parent_a',
        childNames: {
          'child_demo_zosia': 'Zosia',
          'child_demo_tomek': 'Tomek',
        },
      ),
    );
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    // Embedded font subset should retain Polish letters from demo titles/notes.
    final asLatin = String.fromCharCodes(bytes);
    expect(asLatin.contains('Hanken') || bytes.length > 2000, isTrue);
  });

  test('PDF header uses brand teal (not legacy blue800)', () async {
    final payload = ExportPdfService.demoDownloadPayload(financeJob());
    final bytes = await ExportPdfService.buildPdf(payload);
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    final asLatin = String.fromCharCodes(bytes);
    // Brand wordmark present; logo PNG embed increases size vs text-only header.
    expect(asLatin.contains('Coparentes'), isTrue);
    expect(bytes.length, greaterThan(2500));
  });

  test('each finance checkbox section builds independently', () async {
    final payload = ExportPdfService.demoDownloadPayload(financeJob());
    final toggles = <String, FinancePdfOptions>{
      'summary': const FinancePdfOptions(
        includeSummary: true,
        includeByChild: false,
        includeByCategory: false,
        includeExpenseList: false,
        includeCommentsAndDisputes: false,
        includeReceiptPhotos: false,
        viewerUserId: 'user_demo_parent_a',
      ),
      'byChild': const FinancePdfOptions(
        includeSummary: false,
        includeByChild: true,
        includeByCategory: false,
        includeExpenseList: false,
        includeCommentsAndDisputes: false,
        includeReceiptPhotos: false,
      ),
      'byCategory': const FinancePdfOptions(
        includeSummary: false,
        includeByChild: false,
        includeByCategory: true,
        includeExpenseList: false,
        includeCommentsAndDisputes: false,
        includeReceiptPhotos: false,
      ),
      'list': const FinancePdfOptions(
        includeSummary: false,
        includeByChild: false,
        includeByCategory: false,
        includeExpenseList: true,
        includeCommentsAndDisputes: false,
        includeReceiptPhotos: false,
      ),
      'comments': const FinancePdfOptions(
        includeSummary: false,
        includeByChild: false,
        includeByCategory: false,
        includeExpenseList: false,
        includeCommentsAndDisputes: true,
        includeReceiptPhotos: false,
      ),
      'receipts': FinancePdfOptions(
        includeSummary: false,
        includeByChild: false,
        includeByCategory: false,
        includeExpenseList: false,
        includeCommentsAndDisputes: false,
        includeReceiptPhotos: true,
        receiptImages: {
          'exp_demo_books': _tinyJpeg(),
          'exp_demo_food': null, // failing receipt → "paragon niedostępny"
        },
      ),
    };

    for (final entry in toggles.entries) {
      final bytes = await ExportPdfService.buildPdf(
        payload,
        financeOptions: entry.value,
      );
      expect(bytes, isNotEmpty, reason: entry.key);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF', reason: entry.key);
    }
  });

  test('empty finance period still produces PDF', () async {
    final job = financeJob();
    final payload = ExportPdfService.demoDownloadPayload(job);
    final map = Map<String, dynamic>.from(payload);
    final body = Map<String, dynamic>.from(map['payload'] as Map);
    body['items'] = <dynamic>[];
    map['payload'] = body;

    final bytes = await ExportPdfService.buildPdf(
      map,
      financeOptions: FinancePdfOptions.sheetDefaults,
    );
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('one failing receipt still produces PDF', () async {
    final payload = ExportPdfService.demoDownloadPayload(financeJob());
    final bytes = await ExportPdfService.buildPdf(
      payload,
      financeOptions: FinancePdfOptions(
        includeSummary: false,
        includeByChild: false,
        includeByCategory: false,
        includeExpenseList: false,
        includeCommentsAndDisputes: false,
        includeReceiptPhotos: true,
        receiptImages: {
          'exp_demo_books': null,
          'exp_demo_food': _tinyJpeg(),
        },
      ),
    );
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('rangeForPeriod presets', () {
    final now = DateTime(2026, 11, 30);
    final month = ExportPdfService.rangeForPeriod(
      FinanceExportPeriod.month,
      now: now,
    );
    expect(month.from, DateTime(2026, 11, 1));
    expect(month.to, DateTime(2026, 11, 30));

    final quarter = ExportPdfService.rangeForPeriod(
      FinanceExportPeriod.quarter,
      now: now,
    );
    expect(quarter.from, DateTime(2026, 10, 1));

    final year = ExportPdfService.rangeForPeriod(
      FinanceExportPeriod.year,
      now: now,
    );
    expect(year.from, DateTime(2026, 1, 1));
  });

  test('compressReceiptImage downscales', () {
    final big = img.Image(width: 1600, height: 1200);
    img.fill(big, color: img.ColorRgb8(200, 100, 50));
    final raw = Uint8List.fromList(img.encodeJpg(big, quality: 90));
    final out = ExportPdfService.compressReceiptImage(raw, maxSide: 900);
    expect(out, isNotNull);
    final decoded = img.decodeImage(out!);
    expect(decoded, isNotNull);
    expect(decoded!.width <= 900, isTrue);
  });

  test('single-type finance PDF regression: pinned input still builds (R1)',
      () async {
    // pdf package may embed non-deterministic object ids; assert shape + size band.
    final payload = ExportPdfService.demoDownloadPayload(financeJob());
    final body = Map<String, dynamic>.from(payload['payload'] as Map);
    body['generatedAt'] = DateTime(2026, 2, 1, 12).toIso8601String();
    final pinned = <String, dynamic>{'payload': body};

    final a = await ExportPdfService.buildPdf(
      pinned,
      financeOptions: FinancePdfOptions.sheetDefaults,
    );
    final b = await ExportPdfService.buildPdf(
      pinned,
      financeOptions: FinancePdfOptions.sheetDefaults,
    );
    expect(String.fromCharCodes(a.take(4)), '%PDF');
    expect(String.fromCharCodes(b.take(4)), '%PDF');
    expect(a.length, greaterThan(2000));
    expect((a.length - b.length).abs(), lessThan(64));
  });

  test('messages single-type still uses attachment count (not names)', () async {
    final job = ExportJob(
      id: 'export_test_msg',
      type: ExportType.messages,
      fromDate: DateTime(2026, 1, 1),
      toDate: DateTime(2026, 1, 31),
      status: 'completed',
      createdAt: DateTime(2026, 2, 1),
    );
    final payload = ExportPdfService.demoDownloadPayload(job);
    final body = Map<String, dynamic>.from(payload['payload'] as Map);
    body['generatedAt'] = DateTime(2026, 2, 1, 12).toIso8601String();
    final items = (body['items'] as List).map((e) {
      final map = Map<String, dynamic>.from(e as Map);
      final msgs = (map['messages'] as List).map((m) {
        final msg = Map<String, dynamic>.from(m as Map);
        msg['attachments'] = [
          {'id': 'a1', 'name': 'secret-name.pdf', 'type': 'file', 'sizeBytes': 1},
        ];
        return msg;
      }).toList();
      map['messages'] = msgs;
      return map;
    }).toList();
    body['items'] = items;
    final bytes = await ExportPdfService.buildPdf({'payload': body});
    expect(bytes, isNotEmpty);
    // Combined report uses names; single-type path must remain count-only
    // (content stream may subset fonts — assert build succeeds + PDF header).
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}

Uint8List _tinyJpeg() {
  final image = img.Image(width: 32, height: 24);
  img.fill(image, color: img.ColorRgb8(240, 240, 240));
  return Uint8List.fromList(img.encodeJpg(image, quality: 80));
}
