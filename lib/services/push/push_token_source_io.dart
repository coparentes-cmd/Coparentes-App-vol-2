import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'push_token_source.dart';

/// Mobile FCM token source. On iOS Simulator APNs may be unavailable —
/// then we fall back to a deterministic stub so API registration is still testable.
class IoPushTokenSource implements PushTokenSource {
  bool _initialized = false;

  @override
  Future<void> ensureInitialized() async {
    if (_initialized) {
      return;
    }
    try {
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      // Show banners while app is foreground (iOS otherwise swallows them).
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (error) {
      // Simulator / missing GoogleService-Info / Android without google-services:
      // keep going with stub token from getToken().
      debugPrint('[push] Firebase init failed (will use stub token): $error');
    }
    _initialized = true;
  }

  @override
  Future<String?> getToken() async {
    try {
      if (Platform.isIOS) {
        // FCM on iOS needs APNs token first; without it getToken() fails/empty.
        String? apns = await FirebaseMessaging.instance.getAPNSToken();
        for (var i = 0; i < 10 && (apns == null || apns.isEmpty); i++) {
          await Future<void>.delayed(const Duration(milliseconds: 400));
          apns = await FirebaseMessaging.instance.getAPNSToken();
        }
        if (apns == null || apns.isEmpty) {
          if (_isIosSimulator) {
            debugPrint('[push] APNs token still null — using simulator stub');
            return 'sim-stub-ios';
          }
          // Physical device / TestFlight: never register a fake token.
          debugPrint('[push] APNs token still null on device — skip register');
          return null;
        }
      }
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        return token;
      }
    } catch (error) {
      debugPrint('[push] FCM getToken failed: $error');
      if (_isIosSimulator) {
        return 'sim-stub-ios';
      }
      return null;
    }
    if (_isIosSimulator) {
      return 'sim-stub-${defaultTargetPlatform.name.toLowerCase()}';
    }
    return null;
  }
}

/// True on iOS Simulator (stubs OK). False on device / TestFlight / Android.
bool get _isIosSimulator {
  if (!Platform.isIOS) {
    return false;
  }
  // Flutter sets this on the sim; absent on physical devices.
  return Platform.environment.containsKey('SIMULATOR_DEVICE_NAME') ||
      Platform.environment.containsKey('SIMULATOR_HOST_HOME');
}

PushTokenSource createPushTokenSource() => IoPushTokenSource();
