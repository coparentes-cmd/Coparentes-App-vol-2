import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(Future<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadTestAndAppFonts();
  await testMain();
}

Future<void> _loadTestAndAppFonts() async {
  // App bundled fonts used by UI/PDF (Poppins/Inter removed in Stage 9).
  await _loadFontAsset('DMSans', 'assets/fonts/DMSans-Regular.ttf');
  await _loadFontAsset('DMSans', 'assets/fonts/DMSans-Medium.ttf');
  await _loadFontAsset('DMSans', 'assets/fonts/DMSans-SemiBold.ttf');
  await _loadFontAsset('NotoSans', 'assets/fonts/NotoSans-Regular.ttf');
  await _loadFontAsset('NotoSans', 'assets/fonts/NotoSans-Bold.ttf');
}

Future<void> _loadFontAsset(String family, String assetPath) async {
  final ByteData data = await rootBundle.load(assetPath);
  final loader = FontLoader(family);
  loader.addFont(Future<ByteData>.value(data));
  await loader.load();
}
