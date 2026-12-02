import 'dart:typed_data';

import 'share_pdf_file_stub.dart'
    if (dart.library.io) 'share_pdf_file_io.dart'
    if (dart.library.html) 'share_pdf_file_web.dart' as impl;

/// Result of presenting the system share / save UI for a PDF.
enum SharePdfOutcome {
  /// User completed a share/save action (or web download started).
  shared,

  /// User dismissed the share sheet without choosing a target.
  dismissed,

  /// Share UI result unavailable on this platform/channel.
  unavailable,
}

/// Opens the platform share sheet (iOS/Android) or triggers a browser download (web).
Future<SharePdfOutcome> sharePdfFile({
  required String fileName,
  required Uint8List bytes,
  String mimeType = 'application/pdf',
  String? subject,
}) async {
  final raw = await impl.sharePdfFile(
    fileName: fileName,
    bytes: bytes,
    mimeType: mimeType,
    subject: subject,
  );
  return switch (raw) {
    'shared' => SharePdfOutcome.shared,
    'dismissed' => SharePdfOutcome.dismissed,
    _ => SharePdfOutcome.unavailable,
  };
}
