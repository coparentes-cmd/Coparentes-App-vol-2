import 'package:coparentes/theme/brand_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BrandText scale §5', () {
    test('serif / sans family names', () {
      expect(BrandText.serif, 'Newsreader');
      expect(BrandText.sans, 'HankenGrotesk');
    });

    test('Newsreader styles expose expected size/weight/opsz', () {
      _expectNewsreader(BrandText.displayXl, size: 89, weight: 500, tabular: true);
      _expectNewsreader(BrandText.display, size: 41, weight: 600);
      _expectNewsreader(BrandText.h1, size: 40, weight: 500);
      _expectNewsreader(BrandText.h2, size: 30, weight: 500);
      _expectNewsreader(BrandText.amountL, size: 54, weight: 500, tabular: true);
      _expectNewsreader(BrandText.dateL, size: 30, weight: 400);
      _expectNewsreader(BrandText.navItem, size: 26, weight: 600);
      _expectNewsreader(BrandText.item, size: 19, weight: 500);
    });

    test('Hanken styles expose expected size/weight', () {
      _expectHanken(BrandText.body, size: 15, weight: 400);
      _expectHanken(BrandText.bodyStrong, size: 15, weight: 600);
      _expectHanken(BrandText.small, size: 12.75, weight: 400);
      _expectHanken(BrandText.eyebrow, size: 11.25, weight: 700);
      _expectHanken(BrandText.tag, size: 10.25, weight: 600);
      _expectHanken(BrandText.button, size: 15, weight: 600);
      _expectHanken(BrandText.tab, size: 12.5, weight: 500);
      _expectHanken(BrandText.tabActive, size: 12.5, weight: 700);
    });

    test('amount styles use tabular figures', () {
      expect(
        BrandText.displayXl.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(
        BrandText.amountL.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(BrandText.body.fontFeatures, isNull);
    });
  });

  testWidgets('Polish diacritics lay out for Newsreader and Hanken', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              Text(
                BrandText.polishDiacriticsSample,
                style: BrandText.h1,
                key: const Key('brand-newsreader-diacritics'),
              ),
              Text(
                BrandText.polishDiacriticsSample,
                style: BrandText.body,
                key: const Key('brand-hanken-diacritics'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final newsreaderSize =
        tester.getSize(find.byKey(const Key('brand-newsreader-diacritics')));
    final hankenSize =
        tester.getSize(find.byKey(const Key('brand-hanken-diacritics')));

    expect(newsreaderSize.width, greaterThan(0));
    expect(newsreaderSize.height, greaterThan(0));
    expect(hankenSize.width, greaterThan(0));
    expect(hankenSize.height, greaterThan(0));
    expect(find.text(BrandText.polishDiacriticsSample), findsNWidgets(2));
  });
}

void _expectNewsreader(
  TextStyle style, {
  required double size,
  required double weight,
  bool tabular = false,
}) {
  expect(style.fontFamily, BrandText.serif);
  expect(style.fontSize, size);
  expect(style.fontWeight?.value, weight.toInt());
  final variations = style.fontVariations ?? const <FontVariation>[];
  expect(
    variations.any(
      (v) => v.axis == 'opsz' && v.value == size.clamp(6.0, 72.0),
    ),
    isTrue,
    reason: 'opsz should track size clamped to 6..72',
  );
  expect(
    variations.any((v) => v.axis == 'wght' && v.value == weight),
    isTrue,
  );
  if (tabular) {
    expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
  }
}

void _expectHanken(
  TextStyle style, {
  required double size,
  required double weight,
}) {
  expect(style.fontFamily, BrandText.sans);
  expect(style.fontSize, size);
  expect(style.fontWeight?.value, weight.toInt());
  final variations = style.fontVariations ?? const <FontVariation>[];
  expect(
    variations.any((v) => v.axis == 'wght' && v.value == weight),
    isTrue,
  );
}
