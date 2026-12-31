import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:pocketdocs/core/constants/document_categories.dart';
import 'package:pocketdocs/core/providers/app_providers.dart';
import 'package:pocketdocs/data/models/demo_id_card_model.dart';
import 'package:pocketdocs/data/models/document_model.dart';
import 'package:pocketdocs/features/demo_document/demo_id_card_widget.dart';

/// Screen 8: Full Document Viewer for PDF, Image, and Demo ID cards.
class DocumentViewerScreen extends ConsumerStatefulWidget {
  const DocumentViewerScreen({
    super.key,
    required this.documentId,
  });

  final String documentId;

  @override
  ConsumerState<DocumentViewerScreen> createState() =>
      _DocumentViewerScreenState();
}

class _DocumentViewerScreenState extends ConsumerState<DocumentViewerScreen> {
  final PdfViewerController _pdfController = PdfViewerController();
  int _currentPage = 1;
  int _totalPages = 0;
  int _quarterTurns = 0;
  bool _isFullScreen = false;
  bool _markedViewed = false;

  Future<Uint8List> _loadDecryptedBytes(DocumentModel doc) async {
    if (!_markedViewed) {
      _markedViewed = true;
      Future.microtask(() {
        if (mounted) {
          ref.read(documentsProvider.notifier).markViewed(doc);
        }
      });
    }
    return ref
        .read(encryptedFileStorageProvider)
        .readDecryptedFile(doc.filePath);
  }

  @override
  Widget build(BuildContext context) {
    final docsAsync = ref.watch(documentsProvider);

    return docsAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Viewer')),
        body: Center(child: Text('Error: $e')),
      ),
      data: (docs) {
        final doc = docs.where((d) => d.id == widget.documentId).firstOrNull;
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

        return Scaffold(
          backgroundColor: _isFullScreen ? Colors.black : null,
          appBar: _isFullScreen
              ? null
              : AppBar(
                  leading: IconButton(
                    tooltip: 'Back to Details',
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => context.pop(),
                  ),
                  title: Text(
                    doc.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  actions: [
                    if (doc.fileType == DocumentFileType.image)
                      IconButton(
                        tooltip: 'Rotate 90°',
                        onPressed: () => setState(() {
                          _quarterTurns = (_quarterTurns + 1) % 4;
                        }),
                        icon: const Icon(Icons.rotate_right_rounded),
                      ),
                    if (doc.fileType == DocumentFileType.pdf)
                      IconButton(
                        tooltip: 'Fit to Screen',
                        onPressed: () {
                          if (_pdfController.isReady) {
                            _pdfController.setZoom(
                              _pdfController.centerPosition,
                              1.0,
                            );
                          }
                        },
                        icon: const Icon(Icons.fit_screen_rounded),
                      ),
                    IconButton(
                      tooltip: 'Full Screen',
                      onPressed: () => setState(() => _isFullScreen = true),
                      icon: const Icon(Icons.fullscreen_rounded),
                    ),
                  ],
                ),
          body: Stack(
            children: [
              FutureBuilder<Uint8List>(
                future: _loadDecryptedBytes(doc),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError || !snapshot.hasData) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Unable to decrypt document: ${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  final bytes = snapshot.data!;
                  if (doc.fileType == DocumentFileType.demoCard) {
                    final card = DemoIdCardModel.fromUtf8Bytes(bytes);
                    return Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: DemoIdCardWidget(card: card),
                      ),
                    );
                  }

                  if (doc.fileType == DocumentFileType.image) {
                    return Center(
                      child: InteractiveViewer(
                        minScale: 0.5,
                        maxScale: 5.0,
                        child: RotatedBox(
                          quarterTurns: _quarterTurns,
                          child: Image.memory(bytes, fit: BoxFit.contain),
                        ),
                      ),
                    );
                  }

                  return PdfViewer.data(
                    bytes,
                    sourceName: '${doc.id}.pdf',
                    controller: _pdfController,
                    params: PdfViewerParams(
                      onViewerReady: (document, controller) {
                        setState(() {
                          _totalPages = document.pages.length;
                          _currentPage = controller.pageNumber ?? 1;
                        });
                      },
                      onPageChanged: (pageNumber) {
                        if (pageNumber != null) {
                          setState(() => _currentPage = pageNumber);
                        }
                      },
                    ),
                  );
                },
              ),
              if (_isFullScreen)
                Positioned(
                  top: MediaQuery.of(context).padding.top + 12,
                  right: 12,
                  child: FloatingActionButton.small(
                    onPressed: () => setState(() => _isFullScreen = false),
                    child: const Icon(Icons.fullscreen_exit_rounded),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: (!_isFullScreen &&
                  doc.fileType == DocumentFileType.pdf &&
                  _totalPages > 0)
              ? SafeArea(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          tooltip: 'Previous Page',
                          onPressed: _currentPage > 1
                              ? () => _pdfController.goToPage(
                                    pageNumber: _currentPage - 1,
                                  )
                              : null,
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Text(
                          'Page $_currentPage of $_totalPages',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        IconButton(
                          tooltip: 'Next Page',
                          onPressed: _currentPage < _totalPages
                              ? () => _pdfController.goToPage(
                                    pageNumber: _currentPage + 1,
                                  )
                              : null,
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }
}
