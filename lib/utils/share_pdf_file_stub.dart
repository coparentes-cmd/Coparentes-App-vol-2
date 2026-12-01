import 'dart:typed_data';

Future<String> sharePdfFile({
  required String fileName,
  required Uint8List bytes,
  String mimeType = 'application/pdf',
  String? subject,
}) {
  throw UnsupportedError('sharePdfFile is not supported on this platform');
}
