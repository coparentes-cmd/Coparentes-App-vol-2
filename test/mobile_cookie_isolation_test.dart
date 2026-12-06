import 'package:coparentes/services/analytics/analytics_service.dart';
import 'package:coparentes/services/analytics/clarity_bridge_stub.dart';
import 'package:coparentes/services/analytics/ga_bridge_stub.dart';
import 'package:coparentes/services/cookie_consent/cookie_consent_controller.dart';
import 'package:coparentes/services/cookie_consent/cookie_consent_storage_stub.dart';
import 'package:coparentes/widgets/cookie_consent_banner.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mobile / VM isolation: cookie wall must never block native apps.
/// (Significantly different from floating-nav layout tests.)
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  AnalyticsService analytics() => AnalyticsService(
        bridge: GaBridge(),
        clarityBridge: ClarityBridge(),
        measurementId: '',
        clarityProjectId: 'claritytest1',
        isWeb: false,
      );

  test('flutter_test VM is non-web (matches iOS/Android builds)', () {
    expect(kIsWeb, isFalse);
  });

  test('mobile first launch auto-saves reject-optional and hides banner',
      () async {
    final controller = CookieConsentController(
      storage: CookieConsentStorage(),
      analytics: analytics(),
    );
    await controller.initialize();

    expect(controller.ready, isTrue);
    expect(controller.bannerVisible, isFalse);
    expect(controller.consent, isNotNull);
    expect(controller.consent!.necessary, isTrue);
    expect(controller.consent!.analytics, isFalse);
    expect(controller.consent!.marketing, isFalse);
  });

  test('openSettings is a no-op on mobile so grey chip cannot reopen wall',
      () async {
    final controller = CookieConsentController(
      storage: CookieConsentStorage(),
      analytics: analytics(),
    );
    await controller.initialize();
    expect(controller.bannerVisible, isFalse);

    controller.openSettings();

    expect(controller.bannerVisible, isFalse);
    expect(controller.settingsExpanded, isFalse);
  });

  testWidgets('CookieConsentBanner renders nothing on non-web', (tester) async {
    final controller = CookieConsentController(
      storage: CookieConsentStorage(),
      analytics: analytics(),
    );
    await controller.initialize();
    // Force-visible would still be blocked by kIsWeb gate in the widget.
    controller.openSettings();

    await tester.pumpWidget(
      ChangeNotifierProvider<CookieConsentController>.value(
        value: controller,
        child: const MaterialApp(
          home: Scaffold(
            body: Stack(children: [CookieConsentBanner()]),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Szanujemy Twoją prywatność'), findsNothing);
    expect(find.text('Akceptuję wszystkie'), findsNothing);
  });
}
