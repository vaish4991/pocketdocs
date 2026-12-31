import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pocketdocs/core/constants/app_constants.dart';
import 'package:pocketdocs/core/constants/document_categories.dart';
import 'package:pocketdocs/core/providers/app_providers.dart';
import 'package:pocketdocs/core/utils/formatters.dart';
import 'package:pocketdocs/core/utils/validators.dart';
import 'package:pocketdocs/core/widgets/status_badge.dart';
import 'package:pocketdocs/data/models/demo_id_card_model.dart';
import 'package:pocketdocs/data/models/document_model.dart';
import 'package:pocketdocs/features/demo_document/demo_id_card_widget.dart';
import 'package:share_plus/share_plus.dart';

/// Screen 7: Document Details screen.
class DocumentDetailsScreen extends ConsumerWidget {
  const DocumentDetailsScreen({
    super.key,
    required this.documentId,
  });

  final String documentId;

  Future<void> _rename(
    BuildContext context,
    WidgetRef ref,
    DocumentModel doc,
  ) async {
    final controller = TextEditingController(text: doc.title);
    final formKey = GlobalKey<FormState>();

    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Document'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            validator: FileValidators.validateDocumentTitle,
            decoration: const InputDecoration(labelText: 'Document Name'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(controller.text.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newName != null && newName.isNotEmpty) {
      await ref.read(documentsProvider.notifier).renameDocument(doc, newName);
    }
  }

  Future<void> _changeCategory(
    BuildContext context,
    WidgetRef ref,
    DocumentModel doc,
  ) async {
    final selected = await showModalBottomSheet<DocumentCategory>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Select Category',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            ...DocumentCategory.values.map(
              (c) => ListTile(
                leading: Icon(c.icon, color: c.color),
                title: Text(c.label),
                trailing: c == doc.category
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.of(context).pop(c),
              ),
            ),
          ],
        ),
      ),
    );

    if (selected != null) {
      await ref.read(documentsProvider.notifier).changeCategory(doc, selected);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    DocumentModel doc,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Document?'),
        content: Text(
          'Are you sure you want to permanently delete "${doc.title}" from your local encrypted vault? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(documentsProvider.notifier).deleteDocument(doc);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Deleted "${doc.title}".')),
        );
        context.go('/documents');
      }
    }
  }

  Future<void> _shareDocument(
    BuildContext context,
    WidgetRef ref,
    DocumentModel doc,
  ) async {
    if (doc.isDemo) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Demo ID cards are for in-app UI testing only.'),
        ),
      );
      return;
    }

    try {
      final storage = ref.read(encryptedFileStorageProvider);
      final bytes = await storage.readDecryptedFile(doc.filePath);
      final ext = doc.fileType == DocumentFileType.pdf ? 'pdf' : 'jpg';
      final tempFile = await storage.writeTemporaryShareFile(
        fileName: '${doc.title}.$ext',
        plainBytes: bytes,
      );
      await Share.shareXFiles([XFile(tempFile.path)], text: doc.title);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to share document: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docsAsync = ref.watch(documentsProvider);

    return docsAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Document Details')),
        body: Center(child: Text('Error: $e')),
      ),
      data: (docs) {
        final doc = docs.where((d) => d.id == documentId).firstOrNull;
        if (doc == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Document Not Found')),
            body: Center(
              child: ElevatedButton(
                onPressed: () => context.go('/documents'),
                child: const Text('Back to Documents'),
              ),
            ),
          );
        }

        final viewButtonLabel = switch (doc.fileType) {
          DocumentFileType.pdf => 'View PDF',
          DocumentFileType.image => 'View Image',
          DocumentFileType.demoCard => 'View Demo Card',
        };

        return Scaffold(
          appBar: AppBar(
            title: const Text('Document Details'),
            actions: [
              IconButton(
                tooltip: doc.isFavorite ? 'Remove Favorite' : 'Add Favorite',
                onPressed: () =>
                    ref.read(documentsProvider.notifier).toggleFavorite(doc),
                icon: Icon(
                  doc.isFavorite
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: doc.isFavorite ? const Color(0xFFF59E0B) : null,
                ),
              ),
              if (!doc.isDemo)
                IconButton(
                  tooltip: 'Share',
                  onPressed: () => _shareDocument(context, ref, doc),
                  icon: const Icon(Icons.share_outlined),
                ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DocumentPreviewBox(doc: doc),
                  const SizedBox(height: 16),
                  Text(
                    doc.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      doc.isDemo
                          ? StatusBadge.demoDocument()
                          : StatusBadge.userUploaded(),
                      if (!doc.isDemo)
                        const StatusBadge(
                          label: AppConstants.unverifiedUploadLabel,
                          backgroundColor: Color(0xFFFEF3C7),
                          foregroundColor: Color(0xFFB45309),
                          icon: Icons.verified_user_outlined,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => context.push('/viewer/${doc.id}'),
                      icon: Icon(
                        doc.fileType == DocumentFileType.pdf
                            ? Icons.picture_as_pdf_rounded
                            : Icons.visibility_rounded,
                      ),
                      label: Text(viewButtonLabel),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _DetailRow(
                            label: 'Category',
                            value: doc.category.label,
                          ),
                          const Divider(height: 20),
                          _DetailRow(
                            label: 'File Format',
                            value: doc.fileType.label,
                          ),
                          const Divider(height: 20),
                          _DetailRow(
                            label: 'File Size',
                            value: Formatters.fileSize(doc.fileSize),
                          ),
                          const Divider(height: 20),
                          _DetailRow(
                            label: 'Date Added',
                            value: Formatters.dateTime(doc.dateAdded),
                          ),
                          if (doc.lastViewed != null) ...[
                            const Divider(height: 20),
                            _DetailRow(
                              label: 'Last Viewed',
                              value: Formatters.dateTime(doc.lastViewed!),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (doc.tags.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Tags',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: doc.tags
                          .map((t) => Chip(label: Text('#$t')))
                          .toList(),
                    ),
                  ],
                  if (doc.description.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Description',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(doc.description),
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  Text(
                    'Actions',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _rename(context, ref, doc),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Rename'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _changeCategory(context, ref, doc),
                        icon: const Icon(Icons.folder_open_rounded, size: 18),
                        label: const Text('Change Category'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => ref
                            .read(documentsProvider.notifier)
                            .toggleFavorite(doc),
                        icon: Icon(
                          doc.isFavorite
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 18,
                        ),
                        label: Text(
                          doc.isFavorite ? 'Unfavorite' : 'Add to Favorites',
                        ),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.error,
                          side: BorderSide(
                            color: Theme.of(context)
                                .colorScheme
                                .error
                                .withValues(alpha: 0.4),
                          ),
                        ),
                        onPressed: () => _confirmDelete(context, ref, doc),
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        label: const Text('Delete'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.6),
              ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _DocumentPreviewBox extends ConsumerWidget {
  const _DocumentPreviewBox({required this.doc});

  final DocumentModel doc;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<Uint8List>(
      future:
          ref.read(encryptedFileStorageProvider).readDecryptedFile(doc.filePath),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 180,
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Container(
            height: 160,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline_rounded, size: 42),
                SizedBox(height: 8),
                Text('Encrypted Preview Unavailable'),
              ],
            ),
          );
        }

        final bytes = snapshot.data!;
        if (doc.fileType == DocumentFileType.demoCard) {
          final card = DemoIdCardModel.fromUtf8Bytes(bytes);
          return DemoIdCardWidget(card: card);
        }

        if (doc.fileType == DocumentFileType.image) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.memory(
              bytes,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          );
        }

        return Container(
          height: 160,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFECACA)),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.picture_as_pdf_rounded,
                size: 56,
                color: Color(0xFFDC2626),
              ),
              SizedBox(height: 8),
              Text(
                'PDF Document Ready to View',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF991B1B),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
