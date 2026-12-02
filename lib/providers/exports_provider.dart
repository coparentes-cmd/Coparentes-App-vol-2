import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/repositories/export_repository.dart';
import '../models/models.dart';
import '../services/export_pdf_service.dart';
import '../utils/file_download.dart';

class ExportsProvider extends ChangeNotifier {
  final ExportRepository _repository;

  ExportsProvider({required ExportRepository repository})
      : _repository = repository;

  final List<ExportJob> _jobs = [];
  bool _isLoading = false;
  String? _error;

  /// Receipt fetch progress for UI (0…total); null when idle.
  int? receiptProgressCurrent;
  int? receiptProgressTotal;

  List<ExportJob> get jobs => List.unmodifiable(_jobs);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadExports() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final jobs = await _repository.getExports();
      _jobs
        ..clear()
        ..addAll(jobs);
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ExportJob?> createExport({
    required ExportType type,
    required DateTime fromDate,
    required DateTime toDate,
    String? threadId,
  }) async {
    _error = null;
    notifyListeners();

    try {
      final job = await _repository.createExport(
        type: type,
        fromDate: fromDate,
        toDate: toDate,
        threadId: threadId,
      );
      _jobs.insert(0, job);
      notifyListeners();
      return job;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return null;
    }
  }

  Future<Map<String, dynamic>?> downloadExport(String exportId) async {
    _error = null;
    notifyListeners();

    try {
      return await _repository.downloadExport(exportId);
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return null;
    }
  }

  /// [fetchReceipt] — optional; used when [financeOptions.includeReceiptPhotos].
  /// Returns API map with `contentBase64` or null on failure.
  Future<bool> saveExportAsPdf(
    ExportJob job, {
    String languageCode = 'pl',
    FinancePdfOptions? financeOptions,
    Future<Map<String, dynamic>?> Function(String expenseId)? fetchReceipt,
  }) async {
    _error = null;
    receiptProgressCurrent = null;
    receiptProgressTotal = null;
    notifyListeners();

    if (job.status != 'completed') {
      _error = 'Eksport nie jest jeszcze gotowy.';
      notifyListeners();
      return false;
    }

    Map<String, dynamic>? data = await downloadExport(job.id);
    if (data == null && job.id.startsWith('export_demo_')) {
      data = ExportPdfService.demoDownloadPayload(job);
      _error = null;
    }

    if (data == null || data['payload'] == null) {
      _error ??= 'Nie udało się pobrać danych eksportu.';
      notifyListeners();
      return false;
    }

    var options = financeOptions;
    if (options != null &&
        options.includeReceiptPhotos &&
        job.type == ExportType.finances) {
      options = await _attachReceiptImages(
        data,
        options,
        fetchReceipt: fetchReceipt,
      );
    }

    try {
      final bytes = await ExportPdfService.buildPdf(
        data,
        languageCode: languageCode,
        financeOptions: options,
      );
      await saveBytesAsFile(
        fileName: ExportPdfService.fileNameForJob(job),
        mimeType: 'application/pdf',
        bytes: bytes,
      );
      receiptProgressCurrent = null;
      receiptProgressTotal = null;
      notifyListeners();
      return true;
    } catch (error) {
      _error = 'Nie udało się zapisać PDF: $error';
      receiptProgressCurrent = null;
      receiptProgressTotal = null;
      notifyListeners();
      return false;
    }
  }

  Future<FinancePdfOptions> _attachReceiptImages(
    Map<String, dynamic> data,
    FinancePdfOptions options, {
    Future<Map<String, dynamic>?> Function(String expenseId)? fetchReceipt,
  }) async {
    final payload = Map<String, dynamic>.from(data['payload'] as Map? ?? {});
    final items = (payload['items'] as List<dynamic>? ?? const [])
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();

    var filtered = items;
    if (options.childId != null) {
      filtered = items.where((item) {
        final ids = (item['childIds'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList();
        // Empty childIds = „wszystkie dzieci” (same rule as FinanceProvider).
        return ids.isEmpty || ids.contains(options.childId);
      }).toList();
    }

    final ids = filtered
        .where((item) => item['hasReceipt'] == true)
        .map((item) => item['id']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toList();

    final images = Map<String, Uint8List?>.from(options.receiptImages);
    receiptProgressTotal = ids.length;
    receiptProgressCurrent = 0;
    notifyListeners();

    for (var i = 0; i < ids.length; i++) {
      final id = ids[i];
      receiptProgressCurrent = i + 1;
      notifyListeners();

      if (images.containsKey(id)) {
        continue;
      }

      if (fetchReceipt == null) {
        images[id] = null;
        continue;
      }

      try {
        final raw = await fetchReceipt(id);
        final b64 = raw?['contentBase64'] as String?;
        if (b64 == null || b64.isEmpty) {
          images[id] = null;
          continue;
        }
        final bytes = base64Decode(b64);
        images[id] =
            ExportPdfService.compressReceiptImage(Uint8List.fromList(bytes)) ??
                Uint8List.fromList(bytes);
      } catch (_) {
        images[id] = null;
      }
    }

    return options.copyWith(receiptImages: images);
  }

  void clear() {
    _jobs.clear();
    _error = null;
    _isLoading = false;
    receiptProgressCurrent = null;
    receiptProgressTotal = null;
    notifyListeners();
  }

  void initializeSampleData() {
    _jobs.clear();
    _error = null;
    _isLoading = false;

    final now = DateTime.now();
    _jobs.addAll([
      ExportJob(
        id: 'export_demo_001',
        type: ExportType.messages,
        fromDate: now.subtract(const Duration(days: 90)),
        toDate: now,
        status: 'completed',
        manifestHash: 'sha256_export_demo_001',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      ExportJob(
        id: 'export_demo_002',
        type: ExportType.fullPack,
        fromDate: now.subtract(const Duration(days: 30)),
        toDate: now,
        status: 'queued',
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
    ]);
    notifyListeners();
  }
}
