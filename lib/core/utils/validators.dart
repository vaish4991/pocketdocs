import 'package:pocketdocs/core/constants/app_constants.dart';

/// Result of validating an uploaded file before encryption and storage.
class FileValidationResult {
  const FileValidationResult({
    required this.isValid,
    this.errorMessage,
    this.extension = '',
    this.isPdf = false,
    this.isImage = false,
  });

  final bool isValid;
  final String? errorMessage;
  final String extension;
  final bool isPdf;
  final bool isImage;
}

/// Validates file extensions and sizes for local document imports.
class FileValidators {
  FileValidators._();

  static FileValidationResult validateFile({
    required String fileName,
    required int sizeBytes,
  }) {
    if (sizeBytes <= 0) {
      return const FileValidationResult(
        isValid: false,
        errorMessage: 'The selected file is empty (0 bytes).',
      );
    }

    if (sizeBytes > AppConstants.maxFileSizeBytes) {
      return const FileValidationResult(
        isValid: false,
        errorMessage: 'File exceeds the maximum allowed size of 25 MB.',
      );
    }

    final parts = fileName.toLowerCase().split('.');
    if (parts.length < 2) {
      return const FileValidationResult(
        isValid: false,
        errorMessage: 'File must have a valid extension (.pdf, .jpg, .png).',
      );
    }

    final ext = parts.last.trim();
    final isPdf = AppConstants.allowedPdfExtensions.contains(ext);
    final isImage = AppConstants.allowedImageExtensions.contains(ext);

    if (!isPdf && !isImage) {
      return FileValidationResult(
        isValid: false,
        extension: ext,
        errorMessage:
            'Unsupported file type ".$ext". Allowed types: PDF, JPG, JPEG, PNG, WEBP, HEIC.',
      );
    }

    return FileValidationResult(
      isValid: true,
      extension: ext,
      isPdf: isPdf,
      isImage: isImage,
    );
  }

  static String? validateDocumentTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a document name.';
    }
    if (trimmed.length < 2) {
      return 'Document name must be at least 2 characters.';
    }
    if (trimmed.length > 80) {
      return 'Document name must be 80 characters or fewer.';
    }
    return null;
  }

  static String? validatePin(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length < 4 || trimmed.length > 6) {
      return 'PIN must be 4 to 6 digits.';
    }
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) {
      return 'PIN must contain digits only.';
    }
    return null;
  }
}
