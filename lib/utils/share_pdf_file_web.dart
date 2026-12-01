import 'dart:typed_data';

import 'file_download.dart';

/// Web: browser download. Returns a sentinel string consumed by the facade.
Future<String> sharePdfFile({
  required String fileName,
  required Uint8List bytes,
  String mimeType = 'application/pdf',
  String? subject,
}) async {
  await saveBytesAsFile(
    fileName: fileName,
    mimeType: mimeType,
    bytes: bytes,
  );
  return 'shared';
}
