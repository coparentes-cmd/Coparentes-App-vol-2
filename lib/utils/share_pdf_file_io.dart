import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Returns `shared` | `dismissed` | `unavailable`.
Future<String> sharePdfFile({
  required String fileName,
  required Uint8List bytes,
  String mimeType = 'application/pdf',
  String? subject,
}) async {
  final safeName = _sanitizeFileName(fileName);
  final tempDir = await getTemporaryDirectory();
  final file = File(p.join(tempDir.path, safeName));
  await file.writeAsBytes(bytes, flush: true);

  final result = await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: mimeType, name: safeName)],
      subject: subject,
    ),
  );

  switch (result.status) {
    case ShareResultStatus.success:
      return 'shared';
    case ShareResultStatus.dismissed:
      return 'dismissed';
    case ShareResultStatus.unavailable:
      return 'unavailable';
  }
}

String _sanitizeFileName(String fileName) {
  var name = p.basename(fileName.trim());
  name = name.replaceAll('..', '');
  name = name.replaceAll(RegExp(r'[/\\]'), '_');
  name = name.replaceAll(RegExp(r'[^a-zA-Z0-9_\-.]'), '_');
  name = name.replaceAll(RegExp(r'_+'), '_');
  name = name.replaceAll(RegExp(r'^\.+'), '');
  if (name.isEmpty || name == '.' || name == '..') {
    return 'coparentes-raport.pdf';
  }
  return name;
}
