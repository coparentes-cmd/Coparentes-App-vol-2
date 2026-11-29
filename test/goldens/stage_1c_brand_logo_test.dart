import 'dart:typed_data';

import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:coparentes/widgets/brand_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mac vs Linux raster drift — same tolerance pattern as Stage 1b.
class _TolerantGoldenComparator extends LocalFileComparator {
  _TolerantGoldenComparator(super.testFile, {required this.maxDiffPercent});

  final double maxDiffPercent;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed) {
      return true;
    }
    // diffPercent is a non-null 0..1 fraction on current Flutter.
    if (result.diffPercent <= maxDiffPercent) {
      return true;
    }
    return super.compare(imageBytes, golden);
  }
}

Future<void> _pumpLogoGolden(
  WidgetTester tester, {
  required double width,
  required double textScale,
  required Color background,
  required BrandLogo logo,
  required String name,
}) async {
  await tester.binding.setSurfaceSize(Size(width, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  late final BuildContext precacheContext;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: Size(width, 844),
        textScaler: TextScaler.linear(textScale),
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.buildLight(BrandTokens.action),
        home: Builder(
          builder: (context) {
            precacheContext = context;
            return Scaffold(
              backgroundColor: background,
              body: Center(child: logo),
            );
          },
        ),
      ),
    ),
  );
  await tester.runAsync(() async {
    await precacheImage(
      const AssetImage('assets/branding/logo_poziome.png'),
      precacheContext,
    );
  });
  await tester.pumpAndSettle();
  expect(find.byType(Image), findsOneWidget);
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('stage_1c/$name.png'),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GoldenFileComparator previousComparator;

  setUpAll(() {
    previousComparator = goldenFileComparator;
    final base = goldenFileComparator;
    if (base is LocalFileComparator) {
      goldenFileComparator = _TolerantGoldenComparator(
        Uri.parse('${base.basedir}/stage_1c_brand_logo_test.dart'),
        maxDiffPercent: 0.01,
      );
    }
  });

  tearDownAll(() {
    goldenFileComparator = previousComparator;
  });

  group('Stage 1c BrandLogo goldens', () {
    testWidgets('light 390@1.0', (tester) async {
      await _pumpLogoGolden(
        tester,
        width: 390,
        textScale: 1.0,
        background: BrandTokens.bg,
        logo: const BrandLogo(width: 168, height: 54),
        name: 'logo_light_390_1_0',
      );
    });

    testWidgets('light 360@2.0', (tester) async {
      await _pumpLogoGolden(
        tester,
        width: 360,
        textScale: 2.0,
        background: BrandTokens.bg,
        logo: const BrandLogo(width: 168, height: 54),
        name: 'logo_light_360_2_0',
      );
    });

    testWidgets('dark pill 390@1.0', (tester) async {
      await _pumpLogoGolden(
        tester,
        width: 390,
        textScale: 1.0,
        background: BrandTokens.ink,
        logo: const BrandLogo(
          width: 168,
          height: 54,
          onDarkBackground: true,
        ),
        name: 'logo_dark_pill_390_1_0',
      );
    });

    testWidgets('dark pill 430@1.3', (tester) async {
      await _pumpLogoGolden(
        tester,
        width: 430,
        textScale: 1.3,
        background: BrandTokens.olive,
        logo: const BrandLogo(
          width: 168,
          height: 54,
          onDarkBackground: true,
        ),
        name: 'logo_dark_pill_430_1_3',
      );
    });
  });
}
