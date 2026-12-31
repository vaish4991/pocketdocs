import 'package:flutter/material.dart';
import 'package:pocketdocs/core/constants/document_categories.dart';
import 'package:pocketdocs/core/utils/formatters.dart';
import 'package:pocketdocs/core/widgets/status_badge.dart';
import 'package:pocketdocs/data/models/document_model.dart';

/// Displays a document summary card in either list or grid mode.
class DocumentCard extends StatelessWidget {
  const DocumentCard({
    super.key,
    required this.document,
    required this.onTap,
    this.onToggleFavorite,
    this.isGrid = false,
  });

  final DocumentModel document;
  final VoidCallback onTap;
  final VoidCallback? onToggleFavorite;
  final bool isGrid;

  IconData _fileIcon() {
    return switch (document.fileType) {
      DocumentFileType.pdf => Icons.picture_as_pdf_rounded,
      DocumentFileType.image => Icons.image_rounded,
      DocumentFileType.demoCard => Icons.credit_card_rounded,
    };
  }

  Color _fileColor() {
    return switch (document.fileType) {
      DocumentFileType.pdf => const Color(0xFFDC2626),
      DocumentFileType.image => const Color(0xFF0284C7),
      DocumentFileType.demoCard => const Color(0xFF7C3AED),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fileColor = _fileColor();

    if (isGrid) {
      return Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: fileColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(_fileIcon(), color: fileColor, size: 24),
                    ),
                    if (onToggleFavorite != null)
                      IconButton(
                        onPressed: onToggleFavorite,
                        icon: Icon(
                          document.isFavorite
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: document.isFavorite
                              ? const Color(0xFFF59E0B)
                              : theme.colorScheme.onSurface
                                  .withValues(alpha: 0.4),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  document.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  document.category.shortLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
                const Spacer(),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    document.isDemo
                        ? StatusBadge.demoDocument()
                        : StatusBadge.userUploaded(),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      document.fileType.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: fileColor,
                      ),
                    ),
                    Text(
                      Formatters.shortDate(document.dateAdded),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: fileColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_fileIcon(), color: fileColor, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${document.category.shortLabel} • ${document.fileType.label} • ${Formatters.shortDate(document.dateAdded)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        document.isDemo
                            ? StatusBadge.demoDocument()
                            : StatusBadge.userUploaded(),
                        if (!document.isDemo) StatusBadge.unverified(),
                      ],
                    ),
                  ],
                ),
              ),
              if (onToggleFavorite != null)
                IconButton(
                  onPressed: onToggleFavorite,
                  icon: Icon(
                    document.isFavorite
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: document.isFavorite
                        ? const Color(0xFFF59E0B)
                        : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
