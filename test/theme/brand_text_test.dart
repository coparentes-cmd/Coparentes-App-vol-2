import 'package:coparentes/theme/brand_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BrandText five-size scale §5 (Teal T2)', () {
    test('serif / sans family names', () {
      expect(BrandText.serif, 'Newsreader');
      expect(BrandText.sans, 'HankenGrotesk');
    });

    test('hero is Newsreader 34 / 500 tabular', () {
      _expectNewsreader(BrandText.hero, size: 34, weight: 500, tabular: true);
    });

    test('l / m / s / xs are Hanken at book sizes', () {
      _expectHanken(BrandText.l, size: 22, weight: 600);
      _expectHanken(BrandText.m, size: 17, weight: 500);
      _expectHanken(BrandText.s, size: 15, weight: 400);
      _expectHanken(BrandText.xs, size: 13, weight: 600);
    });

    test('palette-F aliases map to five-size tokens', () {
      expect(BrandText.displayXl.fontSize, 34);
      expect(BrandText.display.fontSize, 34);
      expect(BrandText.amountL.fontSize, 34);
      expect(BrandText.displayXl.fontFamily, BrandText.serif);

      expect(BrandText.h1.fontSize, 22);
      expect(BrandText.h2.fontSize, 22);
      expect(BrandText.dateL.fontSize, 22);
      expect(BrandText.navItem.fontSize, 22);
      expect(BrandText.h2.fontFamily, BrandText.sans);

      expect(BrandText.item.fontSize, 17);
      expect(BrandText.item.fontFamily, BrandText.sans);

      expect(BrandText.body.fontSize, 15);
      expect(BrandText.small.fontSize, 15);
      expect(BrandText.bodyStrong.fontSize, 15);
      expect(BrandText.bodyStrong.fontWeight, FontWeight.w600);
      expect(BrandText.button.fontSize, 15);
      expect(BrandText.button.fontWeight, FontWeight.w600);

      expect(BrandText.eyebrow.fontSize, 13);
      expect(BrandText.tag.fontSize, 13);
      expect(BrandText.tab.fontSize, 13);
      expect(BrandText.tab.fontWeight, FontWeight.w500);
      expect(BrandText.tabActive.fontSize, 13);
      expect(BrandText.tabActive.fontWeight, FontWeight.w700);
    });

    test('only hero (and amount aliases) use Newsreader', () {
      expect(BrandText.hero.fontFamily, BrandText.serif);
      expect(BrandText.h2.fontFamily, BrandText.sans);
      expect(BrandText.navItem.fontFamily, BrandText.sans);
      expect(BrandText.item.fontFamily, BrandText.sans);
    });
  });

  group('BrandTextChild frozen pre-T2 metrics', () {
    test('keeps palette-F body / small / eyebrow sizes', () {
      _expectHanken(BrandTextChild.body, size: 15, weight: 400);
      _expectHanken(BrandTextChild.bodyStrong, size: 15, weight: 600);
      _expectHanken(BrandTextChild.small, size: 12.75, weight: 400);
      _expectHanken(BrandTextChild.eyebrow, size: 11.25, weight: 700);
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
                style: BrandText.hero,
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
