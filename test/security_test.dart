import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocketdocs/core/security/encryption_service.dart';
import 'package:pocketdocs/core/security/pin_service.dart';
import 'package:pocketdocs/core/security/secure_key_store.dart';

void main() {
  group('EncryptionService', () {
    late InMemorySecureKeyStore keyStore;
    late EncryptionService encryptionService;

    setUp(() {
      keyStore = InMemorySecureKeyStore();
      encryptionService = EncryptionService(keyStore: keyStore);
    });

    test('encrypts and decrypts bytes round-trip', () async {
      final plain = Uint8List.fromList([1, 2, 3, 4, 5, 42, 99, 255]);
      final encrypted = await encryptionService.encryptBytes(plain);

      expect(encrypted.length, greaterThan(plain.length));
      expect(encrypted, isNot(equals(plain)));

      final decrypted = await encryptionService.decryptBytes(encrypted);
      expect(decrypted, equals(plain));
    });

    test('uses a fresh random nonce for each encryption', () async {
      final plain = Uint8List.fromList('PocketDocs Secret'.codeUnits);
      final enc1 = await encryptionService.encryptBytes(plain);
      final enc2 = await encryptionService.encryptBytes(plain);

      expect(enc1, isNot(equals(enc2)));
      expect(await encryptionService.decryptBytes(enc1), equals(plain));
      expect(await encryptionService.decryptBytes(enc2), equals(plain));
    });

    test('throws DocumentEncryptionException on tampered ciphertext', () async {
      final plain = Uint8List.fromList('Sensitive Document'.codeUnits);
      final encrypted = await encryptionService.encryptBytes(plain);

      // Flip a byte in the ciphertext payload.
      encrypted[encrypted.length - 1] ^= 0xFF;

      expect(
        () => encryptionService.decryptBytes(encrypted),
        throwsA(isA<DocumentEncryptionException>()),
      );
    });
  });

  group('PinService', () {
    late InMemorySecureKeyStore keyStore;
    late PinService pinService;

    setUp(() {
      keyStore = InMemorySecureKeyStore();
      pinService = PinService(keyStore: keyStore);
    });

    test('stores salted hash and verifies PIN', () async {
      expect(await pinService.hasPin(), isFalse);
      await pinService.setPin('4829');
      expect(await pinService.hasPin(), isTrue);

      expect(await pinService.verifyPin('4829'), isTrue);
      expect(await pinService.verifyPin('0000'), isFalse);
    });

    test('enables and disables app lock', () async {
      await pinService.setPin('1234');
      await pinService.setAppLockEnabled(true);
      expect(await pinService.isAppLockEnabled(), isTrue);

      await pinService.setAppLockEnabled(false);
      expect(await pinService.isAppLockEnabled(), isFalse);
    });
  });
}
