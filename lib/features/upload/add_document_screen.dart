import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pocketdocs/core/constants/app_constants.dart';
import 'package:pocketdocs/core/constants/document_categories.dart';
import 'package:pocketdocs/core/providers/app_providers.dart';
import 'package:pocketdocs/core/utils/formatters.dart';
import 'package:pocketdocs/core/utils/validators.dart';
import 'package:pocketdocs/data/services/permission_service.dart';

/// Screen 5: Add Document (PDF, Gallery Image, Camera Photo, or Demo ID).
class AddDocumentScreen extends ConsumerStatefulWidget {
  const AddDocumentScreen({super.key});

  @override
  ConsumerState<AddDocumentScreen> createState() => _AddDocumentScreenState();
}

class _AddDocumentScreenState extends ConsumerState<AddDocumentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _tagsController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  DocumentCategory _selectedCategory = DocumentCategory.personal;
  Uint8List? _selectedBytes;
  String? _selectedFileName;
  DocumentFileType? _selectedFileType;
  bool _isSaving = false;
  double _progress = 0;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: AppConstants.allowedPdfExtensions,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.first;
      final bytes = file.bytes ??
          (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null) {
        _showError('Unable to read the selected PDF file.');
        return;
      }

      _applySelectedFile(
        fileName: file.name,
        bytes: bytes,
      );
    } catch (e) {
      _showError('Failed to pick PDF: $e');
    }
  }

  Future<void> _pickFromGallery() async {
    final perm = await ref.read(permissionServiceProvider).requestGalleryPermission();
    if (perm != MediaPermissionResult.granted) {
      _handleDeniedPermission('Photo Library', perm);
      return;
    }

    try {
      final xFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 92,
      );
      if (xFile == null) return;
      final bytes = await xFile.readAsBytes();
      _applySelectedFile(fileName: xFile.name, bytes: bytes);
    } catch (e) {
      _showError('Failed to select image: $e');
    }
  }

  Future<void> _takePhoto() async {
    final perm = await ref.read(permissionServiceProvider).requestCameraPermission();
    if (perm != MediaPermissionResult.granted) {
      _handleDeniedPermission('Camera', perm);
      return;
    }

    try {
      final xFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 92,
      );
      if (xFile == null) return;
      final bytes = await xFile.readAsBytes();
      _applySelectedFile(fileName: xFile.name, bytes: bytes);
    } catch (e) {
      _showError('Failed to capture photo: $e');
    }
  }

  void _applySelectedFile({
    required String fileName,
    required Uint8List bytes,
  }) {
    final validation = FileValidators.validateFile(
      fileName: fileName,
      sizeBytes: bytes.length,
    );

    if (!validation.isValid) {
      _showError(validation.errorMessage ?? 'Invalid file selected.');
      return;
    }

    setState(() {
      _selectedBytes = bytes;
      _selectedFileName = fileName;
      _selectedFileType =
          validation.isPdf ? DocumentFileType.pdf : DocumentFileType.image;
      if (_titleController.text.trim().isEmpty) {
        final baseName = fileName.contains('.')
            ? fileName.substring(0, fileName.lastIndexOf('.'))
            : fileName;
        _titleController.text = baseName;
      }
    });
  }

  void _handleDeniedPermission(
    String permissionName,
    MediaPermissionResult result,
  ) {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$permissionName Permission Required'),
        content: Text(
          result == MediaPermissionResult.permanentlyDenied
              ? '$permissionName access was permanently denied. Please enable it in your device settings to import documents.'
              : '$permissionName access is needed to select or capture your document.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          if (result == MediaPermissionResult.permanentlyDenied)
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                ref.read(permissionServiceProvider).openDeviceAppSettings();
              },
              child: const Text('Open Settings'),
            ),
        ],
      ),
    );
  }

  Future<void> _saveDocument() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedBytes == null || _selectedFileType == null) {
      _showError('Please select a PDF or image file first.');
      return;
    }

    setState(() {
      _isSaving = true;
      _progress = 0.35;
    });

    try {
      final tags = _tagsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      setState(() => _progress = 0.7);
      final saved =
          await ref.read(documentsProvider.notifier).addUploadedDocument(
                title: _titleController.text,
                category: _selectedCategory,
                fileType: _selectedFileType!,
                plainBytes: _selectedBytes!,
                description: _descriptionController.text,
                tags: tags,
              );

      if (!mounted) return;
      setState(() => _progress = 1.0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved "${saved.title}" to encrypted vault.')),
      );
      context.go('/document/${saved.id}');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _progress = 0;
      });
      _showError('Failed to save document: $e');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Document'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose Source',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.85,
                  children: [
                    _SourceOptionCard(
                      icon: Icons.picture_as_pdf_rounded,
                      color: const Color(0xFFDC2626),
                      title: 'Upload PDF',
                      subtitle: 'Up to 25 MB',
                      onTap: _isSaving ? null : _pickPdf,
                    ),
                    _SourceOptionCard(
                      icon: Icons.photo_library_rounded,
                      color: const Color(0xFF0284C7),
                      title: 'Gallery Image',
                      subtitle: 'JPG, PNG, WEBP',
                      onTap: _isSaving ? null : _pickFromGallery,
                    ),
                    _SourceOptionCard(
                      icon: Icons.camera_alt_rounded,
                      color: const Color(0xFF0D9488),
                      title: 'Take Photo',
                      subtitle: 'Use camera',
                      onTap: _isSaving ? null : _takePhoto,
                    ),
                    _SourceOptionCard(
                      icon: Icons.science_rounded,
                      color: const Color(0xFF7C3AED),
                      title: 'Demo ID Card',
                      subtitle: 'Fictional sample',
                      onTap: _isSaving ? null : () => context.push('/demo-id'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_selectedBytes != null) ...[
                  Card(
                    child: ListTile(
                      leading: Icon(
                        _selectedFileType == DocumentFileType.pdf
                            ? Icons.picture_as_pdf_rounded
                            : Icons.image_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(
                        _selectedFileName ?? 'Selected file',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${_selectedFileType?.label} • ${Formatters.fileSize(_selectedBytes!.length)}',
                      ),
                      trailing: IconButton(
                        tooltip: 'Remove file',
                        onPressed: _isSaving
                            ? null
                            : () {
                                setState(() {
                                  _selectedBytes = null;
                                  _selectedFileName = null;
                                  _selectedFileType = null;
                                });
                              },
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        color: Color(0xFFB45309),
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Files are encrypted and stored locally on this device only. '
                          'Uploaded files are marked "User Uploaded — Unverified".',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _titleController,
                  enabled: !_isSaving,
                  validator: FileValidators.validateDocumentTitle,
                  decoration: const InputDecoration(
                    labelText: 'Document Name *',
                    hintText: 'e.g., Rental Agreement 2026',
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<DocumentCategory>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category *',
                  ),
                  items: DocumentCategory.values
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Row(
                            children: [
                              Icon(c.icon, size: 18, color: c.color),
                              const SizedBox(width: 8),
                              Text(c.label),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _isSaving
                      ? null
                      : (v) {
                          if (v != null) setState(() => _selectedCategory = v);
                        },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _descriptionController,
                  enabled: !_isSaving,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    hintText: 'Add notes about this document...',
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _tagsController,
                  enabled: !_isSaving,
                  decoration: const InputDecoration(
                    labelText: 'Tags (optional, comma-separated)',
                    hintText: 'e.g., lease, 2026, important',
                  ),
                ),
                if (_isSaving) ...[
                  const SizedBox(height: 18),
                  LinearProgressIndicator(value: _progress),
                  const SizedBox(height: 6),
                  const Text('Encrypting and saving locally...'),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveDocument,
                    icon: const Icon(Icons.save_rounded),
                    label: Text(_isSaving ? 'Saving...' : 'Save Document'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SourceOptionCard extends StatelessWidget {
  const _SourceOptionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.6),
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
