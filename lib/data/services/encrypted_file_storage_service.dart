import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pocketdocs/core/security/encryption_service.dart';

/// Stores and retrieves AES-256-GCM encrypted document blobs in the app's
/// private sandbox directory (`<appDocs>/vault/`).
class EncryptedFileStorageService {
  EncryptedFileStorageService({
    required EncryptionService encryptionService,
    Future<Directory> Function()? vaultDirectoryProvider,
  })  : _encryptionService = encryptionService,
        _vaultDirectoryProvider = vaultDirectoryProvider;

  final EncryptionService _encryptionService;
  final Future<Directory> Function()? _vaultDirectoryProvider;

  Future<Directory> _getVaultDir() async {
    final baseDir = _vaultDirectoryProvider != null
        ? await _vaultDirectoryProvider()
        : await getApplicationDocumentsDirectory();
    final vault = Directory(p.join(baseDir.path, 'vault'));
    if (!await vault.exists()) {
      await vault.create(recursive: true);
    }
    return vault;
  }

  /// Encrypts [plainBytes] and writes them to `<vault>/<documentId>.pdoc`.
  /// Returns the encrypted file path.
  Future<String> saveEncryptedFile({
    required String documentId,
    required Uint8List plainBytes,
  }) async {
    final vault = await _getVaultDir();
    final targetPath = p.join(vault.path, '$documentId.pdoc');
    final encrypted = await _encryptionService.encryptBytes(plainBytes);
    final file = File(targetPath);
    await file.writeAsBytes(encrypted, flush: true);
    return targetPath;
  }

  /// Reads and decrypts the file at [encryptedFilePath] in memory.
  Future<Uint8List> readDecryptedFile(String encryptedFilePath) async {
    final file = File(encryptedFilePath);
    if (!await file.exists()) {
      throw const FileSystemException('Encrypted document file not found.');
    }
    final encryptedBytes = await file.readAsBytes();
    return _encryptionService.decryptBytes(encryptedBytes);
  }

  /// Deletes the encrypted file from disk if it exists.
  Future<void> deleteEncryptedFile(String encryptedFilePath) async {
    final file = File(encryptedFilePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Writes a temporary decrypted copy for explicit user-initiated sharing.
  Future<File> writeTemporaryShareFile({
    required String fileName,
    required Uint8List plainBytes,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final tempFile = File(p.join(tempDir.path, safeName));
    await tempFile.writeAsBytes(plainBytes, flush: true);
    return tempFile;
  }

  /// Computes total bytes occupied by encrypted files in the vault.
  Future<int> getVaultStorageBytes() async {
    final vault = await _getVaultDir();
    if (!await vault.exists()) return 0;
    var total = 0;
    await for (final entity in vault.list(followLinks: false)) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }
}
