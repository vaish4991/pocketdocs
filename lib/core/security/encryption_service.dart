import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:pocketdocs/core/constants/app_constants.dart';
import 'package:pocketdocs/core/security/secure_key_store.dart';

/// Exception thrown when local document encryption or decryption fails.
class DocumentEncryptionException implements Exception {
  DocumentEncryptionException(this.message);
  final String message;

  @override
  String toString() => 'DocumentEncryptionException: $message';
}

/// Encrypts and decrypts local document bytes using AES-256-GCM.
///
/// The 256-bit master key is stored in platform-backed [SecureKeyStore]
/// (Android Keystore / iOS Keychain via FlutterSecureStorage).
/// Format: `[12-byte nonce][16-byte GCM MAC][ciphertext]`.
class EncryptionService {
  EncryptionService({required SecureKeyStore keyStore}) : _keyStore = keyStore;

  final SecureKeyStore _keyStore;
  final AesGcm _cipher = AesGcm.with256bits();
  final Random _random = Random.secure();

  static const int _nonceLength = 12;
  static const int _macLength = 16;

  SecretKey? _cachedKey;

  Future<SecretKey> _getOrCreateMasterKey() async {
    if (_cachedKey != null) return _cachedKey!;

    final existing = await _keyStore.read(AppConstants.secureKeyMasterEncryption);
    if (existing != null && existing.isNotEmpty) {
      final bytes = base64Decode(existing);
      if (bytes.length == 32) {
        _cachedKey = SecretKey(bytes);
        return _cachedKey!;
      }
    }

    final keyBytes = Uint8List.fromList(
      List<int>.generate(32, (_) => _random.nextInt(256)),
    );
    await _keyStore.write(
      AppConstants.secureKeyMasterEncryption,
      base64Encode(keyBytes),
    );
    _cachedKey = SecretKey(keyBytes);
    return _cachedKey!;
  }

  /// Encrypts [plainBytes] with a fresh random 12-byte nonce.
  Future<Uint8List> encryptBytes(Uint8List plainBytes) async {
    try {
      final key = await _getOrCreateMasterKey();
      final nonce = List<int>.generate(_nonceLength, (_) => _random.nextInt(256));
      final secretBox = await _cipher.encrypt(
        plainBytes,
        secretKey: key,
        nonce: nonce,
      );

      final result = BytesBuilder(copy: false)
        ..add(secretBox.nonce)
        ..add(secretBox.mac.bytes)
        ..add(secretBox.cipherText);
      return result.toBytes();
    } catch (e) {
      throw DocumentEncryptionException('Failed to encrypt document: $e');
    }
  }

  /// Decrypts [encryptedBytes] and verifies the AES-GCM authentication tag.
  Future<Uint8List> decryptBytes(Uint8List encryptedBytes) async {
    if (encryptedBytes.length < _nonceLength + _macLength) {
      throw DocumentEncryptionException(
        'Encrypted payload is corrupted or truncated.',
      );
    }

    try {
      final key = await _getOrCreateMasterKey();
      final nonce = encryptedBytes.sublist(0, _nonceLength);
      final macBytes =
          encryptedBytes.sublist(_nonceLength, _nonceLength + _macLength);
      final cipherText = encryptedBytes.sublist(_nonceLength + _macLength);

      final secretBox = SecretBox(
        cipherText,
        nonce: nonce,
        mac: Mac(macBytes),
      );
      final clear = await _cipher.decrypt(secretBox, secretKey: key);
      return Uint8List.fromList(clear);
    } catch (e) {
      throw DocumentEncryptionException('Failed to decrypt document: $e');
    }
  }
}
