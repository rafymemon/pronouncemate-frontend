// lib/config.dart
//
// How the app finds the Django backend.
//
// Precedence (first non-empty value wins):
//   1. `--dart-define=API_BASE_URL=http://<host>:8000`  (recommended)
//   2. `_sharedDevServer` — a team LAN / shared dev server, set below.
//   3. `_physicalDeviceIp` — your PC's LAN IP, e.g. 'http://192.168.1.5:8000'.
//      Only needed if you do NOT pass --dart-define. Leave it empty and
//      the emulator/simulator fallback in _detectLocalUrl() is used.
//   4. `_ngrokUrl` — a public tunnel URL, if you are testing off-LAN.
//   5. `_detectLocalUrl()` — automatic fallback for emulator/simulator.
//
// Why there is no `http://127.0.0.1:8000` default any more:
// on a PHYSICAL Android phone, 127.0.0.1 is the phone itself, not the PC
// running Django, so the app could never reach the backend. The old code
// had a non-empty `_physicalDeviceIp = 'http://127.0.0.1:8000'` which
// shadowed the emulator fallback (`10.0.2.2`) and made it dead code.
// The only way 127.0.0.1 works on a physical device is with
// `adb reverse tcp:8000 tcp:8000` (see README) — and even then it must be
// an explicit, documented choice, not a silent default.
//
// Examples:
//   Android emulator:  flutter run
//                        (falls back to http://10.0.2.2:8000)
//   Physical device:   flutter run --dart-define=API_BASE_URL=http://192.168.1.5:8000
//   Physical device:   adb reverse tcp:8000 tcp:8000 && flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
//   iOS simulator:     flutter run
//                        (falls back to http://127.0.0.1:8000)
//
// WEB IS NOT SUPPORTED: this file deliberately avoids `dart:io` (it uses
// `kIsWeb` / `defaultTargetPlatform` from flutter/foundation instead) so
// that config.dart itself compiles for web, but the rest of the app uses
// `dart:io` File/recording APIs (see lib/services/recording_service.dart,
// lib/services/api_service.dart), so `flutter build web` is not expected
// to work. See README.md ("Platform support").

import 'package:flutter/foundation.dart';

class AppConfig {
  // ═══════════════════════════════════════════════════════════
  // TEAM CONFIGURATION — edit these, or prefer --dart-define.
  // ═══════════════════════════════════════════════════════════

  static const String _sharedDevServer = '';

  // Your PC's LAN IP when testing on a physical phone, e.g.
  // 'http://192.168.1.5:8000'. Leave empty to use the automatic
  // emulator/simulator fallback below, or pass --dart-define instead.
  // NEVER put 'http://127.0.0.1:8000' here for a physical device:
  // on the phone, that address is the phone itself.
  static const String _physicalDeviceIp = '';

  static const String _ngrokUrl = '';

  // ═══════════════════════════════════════════════════════════
  // AUTO-DETECTION
  // ═══════════════════════════════════════════════════════════

  static String get baseUrl {
    const envUrl = String.fromEnvironment('API_BASE_URL');
    if (envUrl.isNotEmpty) return envUrl;

    if (_sharedDevServer.isNotEmpty) return _sharedDevServer;

    if (_physicalDeviceIp.isNotEmpty) return _physicalDeviceIp;

    if (_ngrokUrl.isNotEmpty) return _ngrokUrl;

    return _detectLocalUrl();
  }

  static String _detectLocalUrl() {
    // Web has no localhost backend of its own; web is unsupported
    // (see the header comment), so fall through to the desktop value.
    if (kIsWeb) return 'http://127.0.0.1:8000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Android emulator: 10.0.2.2 is the host PC's localhost.
      return 'http://10.0.2.2:8000';
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // iOS simulator shares the Mac's localhost.
      return 'http://127.0.0.1:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  static String? mediaUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;

    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final mediaPath = path.startsWith('/') ? path : '/$path';
    return '$base$mediaPath';
  }
}