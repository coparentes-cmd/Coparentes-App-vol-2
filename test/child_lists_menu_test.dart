import 'package:coparentes/data/api/app_api_client.dart';
import 'package:coparentes/data/local/offline_store.dart';
import 'package:coparentes/data/local/pin_lock_store.dart';
import 'package:coparentes/data/repositories/auth_repository.dart';
import 'package:coparentes/data/repositories/calendar_repository.dart';
import 'package:coparentes/data/repositories/consent_repository.dart';
import 'package:coparentes/data/repositories/messaging_repository.dart';
import 'package:coparentes/features/child/widgets/child_puzzle.dart';
import 'package:coparentes/models/models.dart';
import 'package:coparentes/providers/app_provider.dart';
import 'package:coparentes/screens/child/child_dashboard.dart';
import 'package:coparentes/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Widget / UX test: hamburger list menu (+ Nowa on top, newest first, delete).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('pl_PL', null);
  });

  testWidgets(
    'Lista menu: + Nowa first, new list under it, delete switches away',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      const userId = 'user_child_menu';
      SharedPreferences.setMockInitialValues({});

      final preferences = await SharedPreferences.getInstance();
      final offlineStore = OfflineStore(preferences: preferences);
      final apiClient = AppApiClient(baseUrl: 'http://127.0.0.1:0/api');
      final app = AppProvider(
        authRepository: AuthRepository(
          apiClient: apiClient,
          preferences: preferences,
          offlineStore: offlineStore,
        ),
        consentRepository: ConsentRepository(apiClient: apiClient),
        pinLockStore: PinLockStore(preferences: preferences),
        preferences: preferences,
      );
      final calendar = CalendarProvider(
        repository: CalendarRepository(
          apiClient: apiClient,
          offlineStore: offlineStore,
        ),
      );
      final messaging = MessagingProvider(
        repository: MessagingRepository(
          apiClient: apiClient,
          offlineStore: offlineStore,
        ),
      );
      calendar.initializeSampleData();
      app.configureChildTestSession(
        childUser: AppUser(
          id: userId,
          name: 'Franek',
          email: 'f@x',
          role: UserRole.child,
          createdAt: DateTime(2026, 1, 12),
        ),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: app),
            ChangeNotifierProvider.value(value: calendar),
            ChangeNotifierProvider.value(value: messaging),
          ],
          child: MaterialApp(
            locale: const Locale('pl'),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.buildLight(AppTheme.primaryTeal),
            home: const ChildDashboard(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final listStone = find.byWidgetPredicate(
        (w) => w is ChildPuzzle && w.label == 'Lista',
      );
      await tester.ensureVisible(listStone);
      await tester.tap(listStone);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Lista'), findsWidgets);
      expect(find.byIcon(Icons.menu), findsOneWidget);

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      expect(find.text('Moje listy'), findsOneWidget);
      expect(find.text('+ Nowa'), findsOneWidget);

      // "+ Nowa" is the first actionable row under the sheet title.
      final sheetTitles = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Text),
            ),
          )
          .map((t) => t.data)
          .whereType<String>()
          .toList();
      final nowaIndex = sheetTitles.indexOf('+ Nowa');
      final defaultIndex = sheetTitles.indexOf('Moja lista');
      expect(nowaIndex, greaterThanOrEqualTo(0));
      expect(defaultIndex, greaterThan(nowaIndex));

      await tester.tap(find.text('+ Nowa'));
      await tester.pumpAndSettle();

      expect(find.text('Nowa lista'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'Zakupy');
      await tester.tap(find.text('Utwórz'));
      await tester.pumpAndSettle();

      expect(find.text('Zakupy'), findsWidgets);

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      // Newest list sits directly under "+ Nowa".
      final afterCreate = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Text),
            ),
          )
          .map((t) => t.data)
          .whereType<String>()
          .toList();
      final nowa2 = afterCreate.indexOf('+ Nowa');
      final zakupy = afterCreate.indexOf('Zakupy');
      final moja = afterCreate.indexOf('Moja lista');
      expect(zakupy, equals(nowa2 + 1));
      expect(moja, greaterThan(zakupy));

      await tester.tap(find.byTooltip('Usuń listę').first);
      await tester.pumpAndSettle();
      expect(find.text('Usuń listę'), findsWidgets);
      await tester.tap(find.widgetWithText(FilledButton, 'Usuń'));
      await tester.pumpAndSettle();

      // After deleting "Zakupy", default list remains active.
      expect(find.text('Moja lista'), findsWidgets);
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(find.text('Zakupy'), findsNothing);
    },
  );
}
