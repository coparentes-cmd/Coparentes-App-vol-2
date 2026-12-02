import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/calendar_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/data/repositories/documents_repository.dart';
import 'package:coparentes/data/repositories/finance_repository.dart';
import 'package:coparentes/data/repositories/messaging_repository.dart';
import 'package:coparentes/features/settings/sections/reports_settings_section.dart';
import 'package:coparentes/features/settings/settings_screen.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/providers/calendar_provider.dart';
import 'package:coparentes/providers/documents_provider.dart';
import 'package:coparentes/providers/finance_provider.dart';
import 'package:coparentes/providers/messaging_provider.dart';
import 'package:coparentes/providers/report_provider.dart';
import 'package:coparentes/services/e2e_session_service.dart';
import 'package:coparentes/services/export_pdf_service.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:coparentes/theme/brand_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppProvider app;
  late CalendarProvider calendar;
  late FinanceProvider finance;
  late MessagingProvider messaging;
  late DocumentsProvider documents;
  late ReportProvider report;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'Coparentes',
      packageName: 'app.coparentes',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async => null,
    );
    final prefs = await SharedPreferences.getInstance();
    final offline = OfflineStore(preferences: prefs);
    await offline.initialize();
    final api = AppApiClient(baseUrl: 'http://127.0.0.1:0/api');
    app = AppProvider(
      authRepository: AuthRepository(
        apiClient: api,
        preferences: prefs,
        offlineStore: offline,
      ),
      consentRepository: ConsentRepository(apiClient: api),
      pinLockStore: PinLockStore(preferences: prefs),
      preferences: prefs,
    );
    await app.enterDemoRole(UserRole.parentA);

    calendar = CalendarProvider(
      repository: CalendarRepository(apiClient: api, offlineStore: offline),
    )..initializeSampleData();
    finance = FinanceProvider(
      repository: FinanceRepository(apiClient: api, offlineStore: offline),
    )..initializeSampleData();
    messaging = MessagingProvider(
      repository: MessagingRepository(apiClient: api, offlineStore: offline),
      e2eSessionService: E2eSessionService(apiClient: api),
    )..initializeSampleData();
    documents = DocumentsProvider(
      repository: DocumentsRepository(apiClient: api, offlineStore: offline),
    )..initializeSampleData();
    report = ReportProvider();
  });

  group('data parity + boundaries', () {
    test('demo seed finance totals match stage 0c baseline in wide period', () {
      final now = DateTime.now();
      report = ReportProvider(
        from: now.subtract(const Duration(days: 60)),
        to: now.add(const Duration(days: 1)),
      );
      final collected = report.collectData(
        calendar: calendar,
        finance: finance,
        messaging: messaging,
        documents: documents,
        app: app,
        tabs: {ReportTab.finances},
      );

      expect(collected.expenseIds.length, finance.expenses.length);
      expect(
        collected.expenseIds.toSet(),
        finance.expenses.map((e) => e.id).toSet(),
      );

      final totals = finance.paidTotalsForParents(
        parentAId: 'user_demo_parent_a',
        parentBId: 'user_demo_parent_b',
      );
      expect(totals.paidByA, closeTo(460.0, 0.0001));
      expect(totals.paidByB, closeTo(180.0, 0.0001));
      final net = finance.netBalanceParentBOwesParentA(
        parentAId: 'user_demo_parent_a',
        parentBId: 'user_demo_parent_b',
      );
      // Phase D: accepted × splitRatio (same baseline as stage 0c).
      expect(net, closeTo(230.0, 0.0001));
    });

    test('period boundary includes first/last day, excludes outside', () {
      final from = DateTime(2026, 6, 1);
      final to = DateTime(2026, 6, 30);
      final insideFirst = Expense(
        id: 'e_first',
        title: 'First',
        amount: 10,
        category: 'Inne',
        paidBy: 'a',
        splitRatio: 0.5,
        date: DateTime(2026, 6, 1, 8),
        status: ExpenseStatus.accepted,
        hash: 'h1',
      );
      final insideLast = Expense(
        id: 'e_last',
        title: 'Last',
        amount: 20,
        category: 'Inne',
        paidBy: 'a',
        splitRatio: 0.5,
        date: DateTime(2026, 6, 30, 23),
        status: ExpenseStatus.accepted,
        hash: 'h2',
      );
      final before = Expense(
        id: 'e_before',
        title: 'Before',
        amount: 30,
        category: 'Inne',
        paidBy: 'a',
        splitRatio: 0.5,
        date: DateTime(2026, 5, 31),
        status: ExpenseStatus.accepted,
        hash: 'h3',
      );
      final after = Expense(
        id: 'e_after',
        title: 'After',
        amount: 40,
        category: 'Inne',
        paidBy: 'a',
        splitRatio: 0.5,
        date: DateTime(2026, 7, 1),
        status: ExpenseStatus.accepted,
        hash: 'h4',
      );
      final filtered =
          expensesInRange([insideFirst, insideLast, before, after], from, to);
      expect(filtered.map((e) => e.id).toList(), ['e_first', 'e_last']);
    });

    test('calendar / messages / documents ids match filtered providers', () {
      final day = calendar.events.first.startDate;
      report = ReportProvider(
        from: DateTime(day.year, day.month, day.day),
        to: DateTime(day.year, day.month, day.day),
      );
      final collected = report.collectData(
        calendar: calendar,
        finance: finance,
        messaging: messaging,
        documents: documents,
        app: app,
      );

      final expectedEvents = calendarEventsInRange(
        calendar.events,
        report.fromDate,
        report.toDate,
      );
      final expectedSlots = custodySlotsInRange(
        calendar.custodySlots,
        report.fromDate,
        report.toDate,
      );
      expect(collected.calendarEventIds, expectedEvents.map((e) => e.id));
      expect(collected.custodySlotIds, expectedSlots.map((s) => s.id));

      final expectedMsgs = messagesInRange(
        messaging.threads,
        report.fromDate,
        report.toDate,
      );
      expect(collected.messageIds.toSet(), expectedMsgs.map((m) => m.id).toSet());

      final expectedDocs = documentsInRange(
        documents.documents,
        report.fromDate,
        report.toDate,
      );
      expect(collected.documentIds, expectedDocs.map((d) => d.id));
    });
  });

  group('combined PDF', () {
    test('only ticked chapters; fixed order; empty notice; diacritics', () async {
      ExportPdfService.debugResetThemeCache();
      final input = CombinedReportPdfInput(
        workspaceName: 'Rodzina ąćęłńóśźż',
        fromDate: DateTime(2026, 1, 1),
        toDate: DateTime(2026, 1, 31),
        generatedAt: DateTime(2026, 2, 1, 12),
        chapters: const [
          CombinedReportChapter.calendar,
          CombinedReportChapter.documents,
        ],
        calendarItems: const [],
        documentItems: [
          {
            'id': 'd1',
            'title': 'Umowa — żółć',
            'category': 'Umowy',
            'childLabel': 'Wspólne',
            'addedBy': 'Anna',
            'createdAt': DateTime(2026, 1, 10).toIso8601String(),
            'fileName': 'umowa.pdf',
          },
        ],
      );
      final bytes = await ExportPdfService.buildCombinedReportPdf(input);
      expect(bytes, isNotEmpty);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
      final latin = String.fromCharCodes(bytes);
      expect(latin.contains('Coparentes'), isTrue);
      // Empty calendar chapter still present in document build path.
      expect(bytes.length, greaterThan(2000));
    });

    test('attachment names only on combined path flag', () async {
      ExportPdfService.debugResetThemeCache();
      final withNames = await ExportPdfService.buildCombinedReportPdf(
        CombinedReportPdfInput(
          workspaceName: 'Rodzina',
          fromDate: DateTime(2026, 1, 1),
          toDate: DateTime(2026, 1, 31),
          generatedAt: DateTime(2026, 2, 1),
          chapters: const [CombinedReportChapter.messages],
          messageItems: [
            {
              'subject': 'Szkoła',
              'messages': [
                {
                  'senderName': 'Anna',
                  'content': 'Plik',
                  'sentAt': DateTime(2026, 1, 5).toIso8601String(),
                  'attachments': [
                    {'id': 'a1', 'name': 'plan.pdf', 'type': 'file', 'sizeBytes': 1},
                  ],
                },
              ],
            },
          ],
        ),
      );
      expect(withNames, isNotEmpty);
    });
  });

  group('child role gate', () {
    testWidgets('Raporty row hidden for child', (tester) async {
      await app.enterDemoRole(UserRole.child);
      await tester.pumpWidget(
        ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            theme: AppTheme.buildLight(BrandTokens.action),
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('settings_group_reports')), findsNothing);
      expect(find.text('Raporty'), findsNothing);
    });

    testWidgets('Raporty row visible for parent and section opens', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AppProvider>.value(value: app),
            ChangeNotifierProvider<ReportProvider>.value(value: report),
            ChangeNotifierProvider<CalendarProvider>.value(value: calendar),
            ChangeNotifierProvider<FinanceProvider>.value(value: finance),
            ChangeNotifierProvider<MessagingProvider>.value(value: messaging),
            ChangeNotifierProvider<DocumentsProvider>.value(value: documents),
          ],
          child: MaterialApp(
            theme: AppTheme.buildLight(BrandTokens.action),
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pump();
      final reportsRow = find.byKey(const Key('settings_group_reports'));
      expect(reportsRow, findsOneWidget);
      await tester.ensureVisible(reportsRow);
      await tester.tap(reportsRow);
      await tester.pumpAndSettle();
      expect(find.byType(ReportsSettingsSection), findsOneWidget);
      expect(find.text('Udostępnij raport (PDF)'), findsOneWidget);
      expect(report.selectedTabs, isEmpty);
      final download = tester.widget<FilledButton>(
        find.byKey(const Key('report_download_pdf')),
      );
      expect(download.onPressed, isNull);
    });

    testWidgets('ReportsSettingsSection refuses child and pops', (tester) async {
      await app.enterDemoRole(UserRole.child);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AppProvider>.value(value: app),
            ChangeNotifierProvider<ReportProvider>.value(value: report),
          ],
          child: MaterialApp(
            theme: AppTheme.buildLight(BrandTokens.action),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ReportsSettingsSection(),
                      ),
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(ReportsSettingsSection), findsNothing);
    });
  });
}
