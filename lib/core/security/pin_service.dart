import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:pocketdocs/core/constants/app_constants.dart';
import 'package:pocketdocs/core/security/secure_key_store.dart';

/// Manages local app-lock PIN hashing and verification.
///
/// PINs are NEVER stored in plain text; a random 16-byte salt and SHA-256
/// digest are persisted inside [SecureKeyStore].
class PinService {
  PinService({required SecureKeyStore keyStore}) : _keyStore = keyStore;

  final SecureKeyStore _keyStore;
  final Random _random = Random.secure();

  Future<bool> hasPin() async {
    final hash = await _keyStore.read(AppConstants.secureKeyPinHash);
    return hash != null && hash.isNotEmpty;
  }

  Future<bool> isAppLockEnabled() async {
    final raw = await _keyStore.read(AppConstants.secureKeyAppLockEnabled);
    final pinExists = await hasPin();
    return raw == 'true' && pinExists;
  }

  Future<void> setAppLockEnabled(bool enabled) async {
    await _keyStore.write(
      AppConstants.secureKeyAppLockEnabled,
      enabled ? 'true' : 'false',
    );
  }

  Future<void> setPin(String pin) async {
    final saltBytes = List<int>.generate(16, (_) => _random.nextInt(256));
    final salt = base64Encode(saltBytes);
    final hash = _hashPin(pin, salt);

    await _keyStore.write(AppConstants.secureKeyPinSalt, salt);
    await _keyStore.write(AppConstants.secureKeyPinHash, hash);
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await _keyStore.read(AppConstants.secureKeyPinSalt);
    final expectedHash = await _keyStore.read(AppConstants.secureKeyPinHash);
    if (salt == null || expectedHash == null) return false;

    final actualHash = _hashPin(pin, salt);
    return _constantTimeEquals(actualHash, expectedHash);
  }

  Future<void> clearPin() async {
    await _keyStore.delete(AppConstants.secureKeyPinSalt);
    await _keyStore.delete(AppConstants.secureKeyPinHash);
    await _keyStore.write(AppConstants.secureKeyAppLockEnabled, 'false');
  }

  String _hashPin(String pin, String salt) {
    final input = utf8.encode('$salt:$pin');
    return sha256.convert(input).toString();
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
