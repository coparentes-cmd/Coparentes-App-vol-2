import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(Future<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadTestAndAppFonts();
  await testMain();
}

Future<void> _loadTestAndAppFonts() async {
  // Runtime login fonts kept in test/fonts (Poppins files are present in repo).
  await _loadFontFile('Poppins', 'test/fonts/Poppins-Medium.ttf');
  await _loadFontFile('Poppins', 'test/fonts/Poppins-Bold.ttf');

  // Inter TTF is optional here: load only when file exists.
  final interRegular = File('test/fonts/Inter-Regular.ttf');
  if (interRegular.existsSync()) {
    await _loadFontFile('Inter', 'test/fonts/Inter-Regular.ttf');
  }

  // App bundled fonts used by UI/PDF.
  await _loadFontAsset('DMSans', 'assets/fonts/DMSans-Regular.ttf');
  await _loadFontAsset('DMSans', 'assets/fonts/DMSans-Medium.ttf');
  await _loadFontAsset('DMSans', 'assets/fonts/DMSans-SemiBold.ttf');
  await _loadFontAsset('NotoSans', 'assets/fonts/NotoSans-Regular.ttf');
  await _loadFontAsset('NotoSans', 'assets/fonts/NotoSans-Bold.ttf');
}

Future<void> _loadFontFile(String family, String filePath) async {
  final bytes = await File(filePath).readAsBytes();
  final data = ByteData.view(bytes.buffer);
  final loader = FontLoader(family);
  loader.addFont(Future<ByteData>.value(data));
  await loader.load();
}

Future<void> _loadFontAsset(String family, String assetPath) async {
  final ByteData data = await rootBundle.load(assetPath);
  final loader = FontLoader(family);
  loader.addFont(Future<ByteData>.value(data));
  await loader.load();
}
