import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config/app_environment.dart';
import 'data/api/app_api_client.dart';
import 'data/local/pin_lock_store.dart';
import 'data/local/offline_store.dart';
import 'data/repositories/ai_assistant_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/billing_repository.dart';
import 'data/repositories/consent_repository.dart';
import 'data/repositories/calendar_repository.dart';
import 'data/repositories/documents_repository.dart';
import 'data/repositories/export_repository.dart';
import 'data/repositories/finance_repository.dart';
import 'data/repositories/messaging_repository.dart';
import 'models/models.dart';
import 'providers/app_provider.dart';
import 'providers/calendar_provider.dart';
import 'providers/documents_provider.dart';
import 'providers/exports_provider.dart';
import 'providers/finance_provider.dart';
import 'providers/offline_sync_provider.dart';
import 'providers/report_provider.dart';
import 'screens/auth/role_selection_screen.dart';
import 'screens/auth/auth_home_resolver.dart';
import 'screens/auth/reset_password_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/app_lifecycle_refresher.dart';
import 'widgets/message_notification_listener.dart';
import 'widgets/offline_status_banner.dart';
import 'data/local/locale_store.dart';
import 'services/e2e_session_service.dart';
import 'services/analytics/analytics_navigator_observer.dart';
import 'services/analytics/analytics_service.dart';
import 'services/cookie_consent/cookie_consent_controller.dart';
import 'services/push/push_registration_service.dart';
import 'utils/app_browser_back.dart';
import 'utils/client_platform.dart';
import 'utils/reset_password_url.dart';
import 'utils/url_strategy.dart';
import 'widgets/brand_boot_splash.dart';
import 'widgets/cookie_consent_banner.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerBrandFontLicenses();
  // Path URLs (no /#/) so in-app Safari ← can use #cp=N history without
  // fighting Flutter's default HashUrlStrategy router.
  configureAppUrlStrategy();
  installAppBrowserBackHandling();
  await initializeDateFormatting('pl_PL', null);
  await initializeDateFormatting('en_GB', null);
  final preferences = await SharedPreferences.getInstance();
  final localeStore = LocaleStore(preferences: preferences);
  final offlineStore = OfflineStore(preferences: preferences);
  await offlineStore.initialize();
  final pinLockStore = PinLockStore(preferences: preferences);
  final cookieConsentController = CookieConsentController();
  await cookieConsentController.initialize();
  final apiClient = AppApiClient(baseUrl: AppEnvironment.apiBaseUrl);
  final e2eSessionService = E2eSessionService(apiClient: apiClient);
  final messagingRepository = MessagingRepository(
    apiClient: apiClient,
    offlineStore: offlineStore,
  );
  final exportRepository = ExportRepository(
    apiClient: apiClient,
    offlineStore: offlineStore,
  );
  final calendarRepository = CalendarRepository(
    apiClient: apiClient,
    offlineStore: offlineStore,
  );
  final financeRepository = FinanceRepository(
    apiClient: apiClient,
    offlineStore: offlineStore,
  );
  final documentsRepository = DocumentsRepository(
    apiClient: apiClient,
    offlineStore: offlineStore,
  );
  final consentRepository = ConsentRepository(apiClient: apiClient);
  final billingRepository = BillingRepository(apiClient: apiClient);
  final aiAssistantRepository = AiAssistantRepository(apiClient: apiClient);
  final pushRegistrationService = PushRegistrationService(apiClient: apiClient);

  runApp(
    CoparentesApp(
      authRepository: AuthRepository(
        apiClient: apiClient,
        preferences: preferences,
        offlineStore: offlineStore,
      ),
      consentRepository: consentRepository,
      billingRepository: billingRepository,
      aiAssistantRepository: aiAssistantRepository,
      messagingRepository: messagingRepository,
      exportRepository: exportRepository,
      calendarRepository: calendarRepository,
      financeRepository: financeRepository,
      documentsRepository: documentsRepository,
      offlineStore: offlineStore,
      pinLockStore: pinLockStore,
      apiClient: apiClient,
      localeStore: localeStore,
      preferences: preferences,
      e2eSessionService: e2eSessionService,
      cookieConsentController: cookieConsentController,
      pushRegistrationService: pushRegistrationService,
    ),
  );
}

class CoparentesApp extends StatelessWidget {
  final AuthRepository authRepository;
  final ConsentRepository consentRepository;
  final BillingRepository billingRepository;
  final AiAssistantRepository aiAssistantRepository;
  final MessagingRepository messagingRepository;
  final ExportRepository exportRepository;
  final CalendarRepository calendarRepository;
  final FinanceRepository financeRepository;
  final DocumentsRepository documentsRepository;
  final OfflineStore offlineStore;
  final PinLockStore pinLockStore;
  final AppApiClient apiClient;
  final LocaleStore localeStore;
  final SharedPreferences preferences;
  final E2eSessionService e2eSessionService;
  final CookieConsentController cookieConsentController;
  final PushRegistrationService pushRegistrationService;

  const CoparentesApp({
    super.key,
    required this.authRepository,
    required this.consentRepository,
    required this.billingRepository,
    required this.aiAssistantRepository,
    required this.messagingRepository,
    required this.exportRepository,
    required this.calendarRepository,
    required this.financeRepository,
    required this.documentsRepository,
    required this.offlineStore,
    required this.pinLockStore,
    required this.apiClient,
    required this.localeStore,
    required this.preferences,
    required this.e2eSessionService,
    required this.cookieConsentController,
    required this.pushRegistrationService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<PushRegistrationService>.value(
          value: pushRegistrationService,
        ),
        ChangeNotifierProvider<CookieConsentController>.value(
          value: cookieConsentController,
        ),
        ChangeNotifierProvider(
          create: (_) {
            final appProvider = AppProvider(
              authRepository: authRepository,
              consentRepository: consentRepository,
              billingRepository: billingRepository,
              aiAssistantRepository: aiAssistantRepository,
              pinLockStore: pinLockStore,
              preferences: preferences,
              localeStore: localeStore,
              initialLocale: localeStore.read(),
              e2eSessionService: e2eSessionService,
            );
            apiClient.onUnauthorizedSession =
                appProvider.handleExpiredSession;
            return appProvider;
          },
        ),
        ChangeNotifierProvider(
          create: (_) => MessagingProvider(
            repository: messagingRepository,
            e2eSessionService: e2eSessionService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => CalendarProvider(repository: calendarRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => FinanceProvider(repository: financeRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => DocumentsProvider(repository: documentsRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => ExportsProvider(repository: exportRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => ReportProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) {
            final offlineSync = OfflineSyncProvider(
            apiClient: apiClient,
            messagingRepository: messagingRepository,
            exportRepository: exportRepository,
            calendarRepository: calendarRepository,
            financeRepository: financeRepository,
            documentsRepository: documentsRepository,
            offlineStore: offlineStore,
            refreshMessaging: () async {
              final appProvider = context.read<AppProvider>();
              if (appProvider.isDemoMode) {
                return;
              }
              await context.read<MessagingProvider>().loadThreads(
                    viewerUserId: appProvider.currentUser?.id,
                    notifyEnabled: appProvider.notifyMessages &&
                        !appProvider.highConflictMode,
                    silent: true,
                  );
            },
            refreshFinance: () async {
              final appProvider = context.read<AppProvider>();
              if (appProvider.isDemoMode) {
                return;
              }
              await context.read<FinanceProvider>().load(silent: true);
            },
            refreshData: () async {
              final appProvider = context.read<AppProvider>();
              if (appProvider.isDemoMode) {
                return;
              }
              await context.read<ExportsProvider>().loadExports();
              await context.read<CalendarProvider>().load(silent: true);
              await context.read<FinanceProvider>().load(silent: true);
              await context.read<DocumentsProvider>().load(
                    viewerUserId: appProvider.currentUser?.id,
                  );
            },
            );
            final appProvider = context.read<AppProvider>();
            appProvider.onLoggedOut = offlineSync.pauseAfterLogout;
            appProvider.onLoggedIn = offlineSync.resumeAfterLogin;
            return offlineSync;
          },
        ),
      ],
      child: Consumer<AppProvider>(
        builder: (context, ap, _) {
          return MaterialApp(
            key: ValueKey('app-locale-${ap.locale.languageCode}'),
            title: 'Coparentes',
            debugShowCheckedModeBanner: false,
            // Stage 1b / C8: force light until a dark brand spec exists.
            // Stored preference (ap.themeMode) is left unchanged on the server.
            themeMode: ThemeMode.light,
            locale: ap.locale,
            supportedLocales: const [
              Locale('pl'),
              Locale('en'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            navigatorObservers: [
              AnalyticsNavigatorObserver(),
            ],
            theme: AppTheme.buildLight(ap.colorScheme.primary),
            darkTheme: AppTheme.buildDark(ap.colorScheme.primary),
            builder: (context, child) {
              // Cap system text scale on phones only — web keeps full a11y scale.
              Widget wrapped = _DemoLocaleSync(
                child: AppLifecycleRefresher(
                  child: MessageNotificationListener(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: child ?? const SizedBox.shrink(),
                        ),
                        const Align(
                          alignment: Alignment.topCenter,
                          child: OfflineStatusBanner(),
                        ),
                        const CookieConsentBanner(),
                      ],
                    ),
                  ),
                ),
              );
              if (kIsWeb) {
                return wrapped;
              }
              final mq = MediaQuery.of(context);
              return MediaQuery(
                data: mq.copyWith(
                  textScaler: TextScaler.linear(
                    mq.textScaler.scale(1).clamp(0.9, 1.2),
                  ),
                ),
                child: wrapped,
              );
            },
            home: _ResetPasswordGate(child: const _AppGate()),
          );
        },
      ),
    );
  }
}

class _ResetPasswordGate extends StatefulWidget {
  final Widget child;

  const _ResetPasswordGate({required this.child});

  @override
  State<_ResetPasswordGate> createState() => _ResetPasswordGateState();
}

class _ResetPasswordGateState extends State<_ResetPasswordGate> {
  String? _token;

  @override
  void initState() {
    super.initState();
    _token = readResetPasswordTokenFromUrl();
  }

  @override
  Widget build(BuildContext context) {
    if (_token != null) {
      return ResetPasswordScreen(
        token: _token!,
        onDone: () => setState(() => _token = null),
      );
    }
    return widget.child;
  }
}

class _DemoLocaleSync extends StatelessWidget {
  final Widget child;

  const _DemoLocaleSync({required this.child});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final languageCode = app.language;
    if (app.isDemoMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<CalendarProvider>().localizeDemoSeed(languageCode);
        context.read<FinanceProvider>().localizeDemoSeed(languageCode);
        context.read<MessagingProvider>().localizeDemoSeed(languageCode);
        context.read<AppProvider>().applyDemoWorkspaceName();
      });
    }
    return child;
  }
}

class _AppGate extends StatefulWidget {
  const _AppGate();

  @override
  State<_AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<_AppGate> {
  String? _hydratedUserId;
  bool _e2eCacheBridgeWired = false;
  /// Hold branded splash briefly so cold-start rotation is visible.
  bool _bootSplashMinElapsed = false;
  /// True after spin has finished front-facing and splash may leave.
  bool _bootSplashSettled = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() => _bootSplashMinElapsed = true);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_e2eCacheBridgeWired) {
      return;
    }
    _e2eCacheBridgeWired = true;
    context.read<AppProvider>().onE2eSessionChanged =
        context.read<MessagingProvider>().clearDecryptCaches;
  }

  Widget _bootSplash({required bool settle}) {
    return Scaffold(
      body: BrandBootSplash(
        logoWidth: 200,
        settle: settle,
        onSettled: () {
          if (mounted && !_bootSplashSettled) {
            setState(() => _bootSplashSettled = true);
          }
        },
      ),
    );
  }

  Widget _resolveHome(AppProvider appProvider) {
    final user = appProvider.currentUser;
    if (user == null) {
      if (_hydratedUserId != null) {
        unawaited(
          context.read<PushRegistrationService>().unregisterCurrentDevice(),
        );
      }
      _hydratedUserId = null;
      AnalyticsService.instance.logScreen('auth');
      return const RoleSelectionScreen();
    }

    final enforceMobilePaywall =
        !kIsWeb && isMobileClientPlatform && !appProvider.isDemoMode;

    if (enforceMobilePaywall &&
        !appProvider.billingChecked &&
        user.role != UserRole.child &&
        !user.mustChangePassword) {
      // Brief billing wait: spinning splash without settle gate.
      return _bootSplash(settle: false);
    }

    if (!user.mustChangePassword) {
      _hydrateSession(user.id);
    }

    AnalyticsService.instance.logScreen(
      user.role == UserRole.child ? 'home_child' : 'home_parent',
    );
    return resolveAuthenticatedHome(
      user,
      enforceMobilePaywall: enforceMobilePaywall,
      mobileAccessAllowed: appProvider.mobileAccessAllowed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final gateReady =
        !appProvider.isInitializing && _bootSplashMinElapsed;
    final showBootSplash = !gateReady || !_bootSplashSettled;

    final Widget page = showBootSplash
        ? KeyedSubtree(
            key: const ValueKey<String>('boot-splash'),
            // Settle only when init + min time are done; splash finishes front-on.
            child: _bootSplash(settle: gateReady),
          )
        : KeyedSubtree(
            key: const ValueKey<String>('app-home'),
            child: _resolveHome(appProvider),
          );

    // Soft unfold: splash fades out, start screen fades + scales in (no hard cut).
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 560),
      reverseDuration: const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        );
      },
      transitionBuilder: (child, animation) {
        final isSplash = child.key == const ValueKey<String>('boot-splash');
        if (isSplash) {
          return FadeTransition(opacity: animation, child: child);
        }
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            alignment: Alignment.center,
            child: child,
          ),
        );
      },
      child: page,
    );
  }

  void _hydrateSession(String userId) {
    if (_hydratedUserId == userId) {
      return;
    }

    _hydratedUserId = userId;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        return;
      }

      final messagingProvider = context.read<MessagingProvider>();
      final exportsProvider = context.read<ExportsProvider>();
      final calendarProvider = context.read<CalendarProvider>();
      final financeProvider = context.read<FinanceProvider>();
      final documentsProvider = context.read<DocumentsProvider>();
      final offlineProvider = context.read<OfflineSyncProvider>();
      final isDemoMode = context.read<AppProvider>().isDemoMode;

      if (isDemoMode) {
        messagingProvider.clear();
        exportsProvider.clear();
        calendarProvider.clear();
        financeProvider.clear();
        documentsProvider.clear();

        // Seed messaging/finance/exports synchronously BEFORE any await so
        // IndexedStack panels (e.g. InlineCategoryChatPanel) never resolve
        // against an empty provider and stick on "Nie udało się otworzyć…".
        if (context.read<AppProvider>().currentUser?.role == UserRole.child) {
          messagingProvider.initializeChildSampleData();
        } else {
          messagingProvider.initializeSampleData();
        }
        financeProvider.initializeSampleData();
        exportsProvider.initializeSampleData();
        documentsProvider.initializeSampleData();

        // Always re-seed demo calendar so the fixed day (10.08.2026) and
        // sample events are not replaced by a stale offline snapshot.
        calendarProvider.initializeSampleData();
        final languageCode = context.read<AppProvider>().language;
        calendarProvider.localizeDemoSeed(languageCode);
        financeProvider.localizeDemoSeed(languageCode);
        messagingProvider.localizeDemoSeed(languageCode);
        context.read<AppProvider>().applyDemoWorkspaceName();
      } else {
        final appProvider = context.read<AppProvider>();
        final role = appProvider.currentUser?.role;
        final isChild = role == UserRole.child;

        // Sync GA4 with ANALYTICS consent (no-op for child / denied).
        await appProvider.loadUserConsents();

        if (isChild) {
          await messagingProvider.loadThreads(
            viewerUserId: appProvider.currentUser?.id,
            notifyEnabled: appProvider.notifyMessages,
          );
          await calendarProvider.load();
        } else {
          await messagingProvider.loadThreads(
            viewerUserId: appProvider.currentUser?.id,
            notifyEnabled: appProvider.notifyMessages,
          );
          await exportsProvider.loadExports();
          await offlineProvider.refreshStatus();
          await calendarProvider.load();
          await financeProvider.load();
          await documentsProvider.load(viewerUserId: appProvider.currentUser?.id);
        }

        // F2b: register FCM/sim stub token after session hydrate (mobile only).
        unawaited(
          context.read<PushRegistrationService>().registerForCurrentUser(),
        );
      }
    });
  }

}

/// Registers OFL texts for bundled brand faces (Newsreader, Hanken Grotesk).
/// GoogleFonts runtime fetch is not used in this app (Kinga decision 2B) — no config needed.
void _registerBrandFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      const ['Newsreader'],
      await rootBundle.loadString('assets/fonts/licenses/OFL-Newsreader.txt'),
    );
    yield LicenseEntryWithLineBreaks(
      const ['HankenGrotesk'],
      await rootBundle.loadString('assets/fonts/licenses/OFL-HankenGrotesk.txt'),
    );
  });
}
