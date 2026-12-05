import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fori_madad/core/utils/contact_utils.dart';
import 'package:fori_madad/core/utils/firebase_error_messages.dart';
import 'package:fori_madad/core/utils/formatters.dart';

void main() {
  group('formatDistance', () {
    test('under 1 km shows meters', () {
      expect(formatDistance(0.45), '450 m');
      expect(formatDistance(0.05), '50 m');
    });

    test('under 10 km shows one decimal', () {
      expect(formatDistance(3.2), '3.2 km');
      expect(formatDistance(9.99), '10.0 km');
    });

    test('10 km and above rounds', () {
      expect(formatDistance(12.8), '13 km');
    });
  });

  group('contact utils', () {
    test('tel uri keeps the raw phone number', () {
      // Spaces are URI-encoded (dialers still handle them).
      expect(
        telUri('+92 300 1234567').toString(),
        'tel:+92%20300%201234567',
      );
      expect(telUri('+923001234567').toString(), 'tel:+923001234567');
    });

    test('WhatsApp uri normalizes +92 / 0 / spaces', () {
      final Uri uri = whatsAppUri(name: 'Ali', phone: '+92 300 1234567');
      expect(uri.host, 'wa.me');
      expect(uri.path, '/923001234567');
      expect(
        uri.queryParameters['text'],
        contains('Salam Ali! I found your profile on ForiMadad'),
      );
    });

    test('WhatsApp uri handles numbers without country code', () {
      final Uri uri = whatsAppUri(name: 'Ali', phone: '0333-9876543');
      expect(uri.path, '/923339876543');
    });

    test('open maps uri embeds coordinates', () {
      expect(
        openMapsUri(31.5204, 74.3587).toString(),
        'https://www.google.com/maps/search/?api=1&query=31.5204,74.3587',
      );
    });
  });

  group('friendlyFirebaseError', () {
    test('maps auth error codes to friendly text', () {
      expect(
        friendlyFirebaseError(
          FirebaseAuthException(code: 'wrong-password'),
        ),
        contains('Incorrect email or password'),
      );
      expect(
        friendlyFirebaseError(
          FirebaseAuthException(code: 'email-already-in-use'),
        ),
        contains('already exists'),
      );
      expect(
        friendlyFirebaseError(
          FirebaseAuthException(code: 'weak-password'),
        ),
        contains('weak'),
      );
      expect(
        friendlyFirebaseError(
          FirebaseAuthException(code: 'network-request-failed'),
        ),
        contains('Network error'),
      );
    });

    test('falls back gracefully for unknown errors', () {
      expect(friendlyFirebaseError(StateError('boom')), isNotEmpty);
    });
  });
}
