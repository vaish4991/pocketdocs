import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pocketdocs/core/constants/app_constants.dart';
import 'package:pocketdocs/core/constants/document_categories.dart';
import 'package:pocketdocs/core/providers/app_providers.dart';
import 'package:pocketdocs/core/routing/app_router.dart';
import 'package:pocketdocs/core/theme/app_theme.dart';
import 'package:pocketdocs/core/widgets/document_card.dart';
import 'package:pocketdocs/core/widgets/empty_state_view.dart';
import 'package:pocketdocs/core/widgets/pocketdocs_logo.dart';
import 'package:pocketdocs/data/models/document_model.dart';

/// Screen 3: Home Dashboard.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _openDocumentsWithPreset(
    BuildContext context,
    WidgetRef ref,
    DocumentsFilterPreset preset,
  ) {
    ref.read(documentsFilterPresetProvider.notifier).state = preset;
    context.go('/documents');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final docsAsync = ref.watch(documentsProvider);
    final profileAsync = ref.watch(profileNotifierProvider);

    final displayName = profileAsync.valueOrNull?.displayName ?? 'PocketDocs User';

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(documentsProvider.notifier).refresh(),
          child: CustomScrollView(
            slivers: [
              // Top header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    children: [
                      const PocketDocsLogo(size: 42),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppConstants.appName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                            Text(
                              'Welcome, $displayName',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.65),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Activity',
                        onPressed: () => context.go('/activity'),
                        icon: const Icon(Icons.notifications_none_rounded),
                      ),
                      IconButton(
                        tooltip: 'Profile',
                        onPressed: () => context.go('/profile'),
                        icon: CircleAvatar(
                          radius: 16,
                          backgroundColor:
                              theme.colorScheme.primary.withValues(alpha: 0.12),
                          child: Icon(
                            Icons.person_rounded,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Search bar + Add Document CTA
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => context.go('/search'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: theme.cardTheme.color,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: theme.dividerColor.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search_rounded,
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.55),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Search documents, tags, categories...',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.55),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppTheme.royalBlue, AppTheme.royalBlueDark],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.royalBlue.withValues(alpha: 0.25),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Offline Document Vault',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Add PDFs, photos, or a fictional Demo ID card.',
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.85),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: () => context.push('/upload'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppTheme.royalBlue,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                              ),
                              icon: const Icon(Icons.add_rounded, size: 20),
                              label: const Text('Add Document'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Quick Access Cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
                  child: Text(
                    'Quick Access',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: docsAsync.when(
                  data: (docs) => _QuickAccessGrid(
                    docs: docs,
                    onMyDocs: () => _openDocumentsWithPreset(
                      context,
                      ref,
                      const DocumentsFilterPreset(),
                    ),
                    onRecentlyViewed: () => _openDocumentsWithPreset(
                      context,
                      ref,
                      const DocumentsFilterPreset(recentlyViewedOnly: true),
                    ),
                    onDemoDocs: () => _openDocumentsWithPreset(
                      context,
                      ref,
                      const DocumentsFilterPreset(demoOnly: true),
                    ),
                    onFavorites: () => _openDocumentsWithPreset(
                      context,
                      ref,
                      const DocumentsFilterPreset(favoritesOnly: true),
                    ),
                  ),
                  loading: () => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (e, _) => Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text('Unable to load quick access: $e'),
                  ),
                ),
              ),

              // Document Categories with dynamic counts
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                  child: Text(
                    'Categories',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: docsAsync.when(
                  data: (docs) {
                    final counts = <DocumentCategory, int>{
                      for (final c in DocumentCategory.values) c: 0,
                    };
                    for (final doc in docs) {
                      counts[doc.category] = (counts[doc.category] ?? 0) + 1;
                    }
                    return SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 220,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.55,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final cat = DocumentCategory.values[index];
                          final count = counts[cat] ?? 0;
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _openDocumentsWithPreset(
                                context,
                                ref,
                                DocumentsFilterPreset(category: cat),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: cat.color
                                                .withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Icon(
                                            cat.icon,
                                            color: cat.color,
                                            size: 20,
                                          ),
                                        ),
                                        Text(
                                          '$count',
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            color: cat.color,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      cat.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: DocumentCategory.values.length,
                      ),
                    );
                  },
                  loading: () => const SliverToBoxAdapter(
                    child: SizedBox.shrink(),
                  ),
                  error: (_, __) => const SliverToBoxAdapter(
                    child: SizedBox.shrink(),
                  ),
                ),
              ),

              // Recently Added Documents
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recently Added',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton(
                        onPressed: () => _openDocumentsWithPreset(
                          context,
                          ref,
                          const DocumentsFilterPreset(),
                        ),
                        child: const Text('See All'),
                      ),
                    ],
                  ),
                ),
              ),
              docsAsync.when(
                data: (docs) {
                  if (docs.isEmpty) {
                    return SliverToBoxAdapter(
                      child: EmptyStateView(
                        icon: Icons.note_add_outlined,
                        title: 'Your wallet is empty',
                        subtitle:
                            'Add a PDF, photo, or create a fictional Demo ID card to get started.',
                        actionLabel: 'Add Document',
                        onAction: () => context.push('/upload'),
                      ),
                    );
                  }
                  final recent = docs.take(5).toList();
                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                    sliver: SliverList.separated(
                      itemCount: recent.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final doc = recent[index];
                        return DocumentCard(
                          document: doc,
                          onTap: () => context.push('/document/${doc.id}'),
                          onToggleFavorite: () => ref
                              .read(documentsProvider.notifier)
                              .toggleFavorite(doc),
                        );
                      },
                    ),
                  );
                },
                loading: () => const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text('Error loading documents: $e'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAccessGrid extends StatelessWidget {
  const _QuickAccessGrid({
    required this.docs,
    required this.onMyDocs,
    required this.onRecentlyViewed,
    required this.onDemoDocs,
    required this.onFavorites,
  });

  final List<DocumentModel> docs;
  final VoidCallback onMyDocs;
  final VoidCallback onRecentlyViewed;
  final VoidCallback onDemoDocs;
  final VoidCallback onFavorites;

  @override
  Widget build(BuildContext context) {
    final recentViewedCount = docs.where((d) => d.lastViewed != null).length;
    final demoCount = docs.where((d) => d.isDemo).length;
    final favCount = docs.where((d) => d.isFavorite).length;

    final items = [
      (
        'My Documents',
        '${docs.length} files',
        Icons.folder_rounded,
        AppTheme.royalBlue,
        onMyDocs,
      ),
      (
        'Recently Viewed',
        '$recentViewedCount files',
        Icons.visibility_rounded,
        const Color(0xFF0284C7),
        onRecentlyViewed,
      ),
      (
        'Demo Documents',
        '$demoCount cards',
        Icons.science_rounded,
        const Color(0xFF7C3AED),
        onDemoDocs,
      ),
      (
        'Favorites',
        '$favCount starred',
        Icons.star_rounded,
        const Color(0xFFD97706),
        onFavorites,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.15,
        ),
        itemBuilder: (context, index) {
          final (title, subtitle, icon, color, onTap) = items[index];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: color, size: 20),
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
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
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
        },
      ),
    );
  }
}
