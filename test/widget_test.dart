// Smoke + unit tests for PronounceMate.
//
// These tests deliberately do NOT pump `PronounceMateApp`: the real app
// entry point calls `Firebase.initializeApp()` in main(), which has no
// Firebase project configured in a test environment. Instead they cover
// the parts that can run without Firebase or a backend:
//   - Validators (pure Dart)
//   - AppConfig URL helpers (pure Dart; the default base URL is
//     platform-dependent, so tests only assert its shape)
//   - WelcomeScreen (pure widgets, no services)
//
// Run with: flutter test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pronouncemate/config.dart';
import 'package:pronouncemate/screens/welcome_screen.dart';
import 'package:pronouncemate/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email accepts a valid address and rejects bad ones', () {
      expect(Validators.email('student@example.com'), isNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('a@b'), isNotNull);
    });

    test('username requires 3-30 letters, digits, _ or .', () {
      expect(Validators.username('areesha_22'), isNull);
      expect(Validators.username('ab'), isNotNull);
      expect(Validators.username('has space'), isNotNull);
      expect(Validators.username(''), isNotNull);
    });

    test('newPassword enforces length and rejects numeric-only', () {
      expect(Validators.newPassword('correct horse'), isNull);
      expect(Validators.newPassword('short'), isNotNull);
      expect(Validators.newPassword('12345678'), isNotNull);
      expect(
        Validators.newPassword('areesha123', username: 'areesha'),
        isNotNull,
      );
    });

    test('otp requires exactly 6 digits', () {
      expect(Validators.otp('123456'), isNull);
      expect(Validators.otp('123'), isNotNull);
      expect(Validators.otp(''), isNotNull);
    });

    test('confirm matches the original password', () {
      expect(Validators.confirm('same', 'same'), isNull);
      expect(Validators.confirm('one', 'two'), isNotNull);
    });
  });

  group('AppConfig', () {
    test('baseUrl is an http(s) URL on port 8000 by default', () {
      // No --dart-define is passed under `flutter test`, so this is the
      // automatic fallback (10.0.2.2 on the Android test platform,
      // 127.0.0.1 elsewhere). Either way it must be a usable dev URL.
      expect(AppConfig.baseUrl, startsWith('http://'));
      expect(AppConfig.baseUrl, endsWith(':8000'));
    });

    test('mediaUrl passes absolute URLs through and joins relative paths',
        () {
      expect(AppConfig.mediaUrl(null), isNull);
      expect(AppConfig.mediaUrl(''), isNull);
      expect(
        AppConfig.mediaUrl('https://example.com/a.mp3'),
        'https://example.com/a.mp3',
      );
      final joined = AppConfig.mediaUrl('/media/a.mp3')!;
      expect(joined, startsWith(AppConfig.baseUrl));
      expect(joined, endsWith('/media/a.mp3'));
    });
  });

  testWidgets('WelcomeScreen renders and tapping continues', (tester) async {
    var continued = false;
    await tester.pumpWidget(
      MaterialApp(
        home: WelcomeScreen(onContinue: () => continued = true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Speak clearly. Practice confidently.'), findsOneWidget);

    await tester.tap(find.byType(WelcomeScreen));
    await tester.pump();
    expect(continued, isTrue);
  });
}
