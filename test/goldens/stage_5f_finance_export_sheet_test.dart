import 'dart:typed_data';

import 'package:coparentes/models/models.dart';
import 'package:coparentes/screens/exports/exports_screen.dart';
import 'package:coparentes/services/export_pdf_service.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

class _TolerantGoldenComparator extends LocalFileComparator {
  _TolerantGoldenComparator(super.testFile, {required this.maxDiffPercent});

  final double maxDiffPercent;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed) return true;
    if (result.diffPercent <= maxDiffPercent) return true;
    return super.compare(imageBytes, golden);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GoldenFileComparator previousComparator;

  setUpAll(() {
    previousComparator = goldenFileComparator;
    final base = goldenFileComparator;
    if (base is LocalFileComparator) {
      goldenFileComparator = _TolerantGoldenComparator(
        Uri.parse('${base.basedir}/stage_5f_finance_export_sheet_test.dart'),
        maxDiffPercent: 0.06,
      );
    }
  });

  tearDownAll(() {
    goldenFileComparator = previousComparator;
  });

  Future<void> pumpSheet(
    WidgetTester tester, {
    required double width,
    required double textScale,
    required String goldenName,
  }) async {
    await tester.binding.setSurfaceSize(Size(width, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    // Demo / fake test-family children only (privacy).
    final children = [
      ChildProfile(
        id: 'child_demo_zosia',
        name: 'Zosia',
        dateOfBirth: DateTime(2016, 3, 1),
      ),
      ChildProfile(
        id: 'child_demo_tomek',
        name: 'Tomek',
        dateOfBirth: DateTime(2018, 7, 12),
      ),
    ];

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: Size(width, 844),
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.buildLight(BrandTokens.action),
          locale: const Locale('pl'),
          supportedLocales: const [Locale('pl'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            backgroundColor: BrandTokens.bg,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: FinanceExportConfigBody(
                  period: FinanceExportPeriod.month,
                  fromDate: DateTime(2026, 11, 1),
                  toDate: DateTime(2026, 11, 30),
                  childId: null,
                  children: children,
                  options: FinancePdfOptions.sheetDefaults,
                  onPeriodChanged: (_) {},
                  onFromChanged: (_) {},
                  onToChanged: (_) {},
                  onChildChanged: (_) {},
                  onOptionsChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await expectLater(
      find.byType(FinanceExportConfigBody),
      matchesGoldenFile('stage_5f/$goldenName.png'),
    );
  }

  group('Stage 5f finance export sheet goldens', () {
    testWidgets('sheet 360@1.0', (tester) async {
      await pumpSheet(
        tester,
        width: 360,
        textScale: 1.0,
        goldenName: 'finance_export_sheet_360',
      );
    });

    testWidgets('sheet 390@1.0', (tester) async {
      await pumpSheet(
        tester,
        width: 390,
        textScale: 1.0,
        goldenName: 'finance_export_sheet_390',
      );
    });

    testWidgets('sheet 430@1.0', (tester) async {
      await pumpSheet(
        tester,
        width: 430,
        textScale: 1.0,
        goldenName: 'finance_export_sheet_430',
      );
    });

    testWidgets('sheet 390@1.3', (tester) async {
      await pumpSheet(
        tester,
        width: 390,
        textScale: 1.3,
        goldenName: 'finance_export_sheet_390_ts13',
      );
    });

    testWidgets('sheet 390@2.0', (tester) async {
      await pumpSheet(
        tester,
        width: 390,
        textScale: 2.0,
        goldenName: 'finance_export_sheet_390_ts20',
      );
    });
  });
}
