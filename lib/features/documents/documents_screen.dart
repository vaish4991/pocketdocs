import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pocketdocs/core/constants/document_categories.dart';
import 'package:pocketdocs/core/providers/app_providers.dart';
import 'package:pocketdocs/core/routing/app_router.dart';
import 'package:pocketdocs/core/widgets/document_card.dart';
import 'package:pocketdocs/core/widgets/empty_state_view.dart';
import 'package:pocketdocs/data/models/document_model.dart';
import 'package:pocketdocs/data/repositories/document_repository.dart';

/// Screen 4: Document Management screen with Grid/List, Search, Filter & Sort.
class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isGrid = false;
  DocumentCategory? _selectedCategory;
  bool _favoritesOnly = false;
  bool _demoOnly = false;
  bool _recentlyViewedOnly = false;
  DocumentSortOption _sortOption = DocumentSortOption.dateNewest;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyPresetIfAny() {
    final preset = ref.read(documentsFilterPresetProvider);
    if (preset != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _selectedCategory = preset.category;
          _favoritesOnly = preset.favoritesOnly;
          _demoOnly = preset.demoOnly;
          _recentlyViewedOnly = preset.recentlyViewedOnly;
        });
        ref.read(documentsFilterPresetProvider.notifier).state = null;
      });
    }
  }

  List<DocumentModel> _filterAndSort(List<DocumentModel> input) {
    var list = input.where((doc) {
      if (_selectedCategory != null && doc.category != _selectedCategory) {
        return false;
      }
      if (_favoritesOnly && !doc.isFavorite) return false;
      if (_demoOnly && !doc.isDemo) return false;
      if (_recentlyViewedOnly && doc.lastViewed == null) return false;

      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        final matches = doc.title.toLowerCase().contains(q) ||
            doc.category.label.toLowerCase().contains(q) ||
            doc.description.toLowerCase().contains(q) ||
            doc.tags.any((t) => t.toLowerCase().contains(q));
        if (!matches) return false;
      }
      return true;
    }).toList();

    if (_recentlyViewedOnly) {
      list.sort((a, b) => (b.lastViewed ?? b.dateAdded)
          .compareTo(a.lastViewed ?? a.dateAdded));
      return list;
    }

    switch (_sortOption) {
      case DocumentSortOption.dateNewest:
        list.sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
      case DocumentSortOption.dateOldest:
        list.sort((a, b) => a.dateAdded.compareTo(b.dateAdded));
      case DocumentSortOption.titleAsc:
        list.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
      case DocumentSortOption.titleDesc:
        list.sort(
          (a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()),
        );
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    _applyPresetIfAny();
    final docsAsync = ref.watch(documentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Documents'),
        actions: [
          IconButton(
            tooltip: _isGrid ? 'List View' : 'Grid View',
            onPressed: () => setState(() => _isGrid = !_isGrid),
            icon: Icon(
              _isGrid ? Icons.view_list_rounded : Icons.grid_view_rounded,
            ),
          ),
          PopupMenuButton<DocumentSortOption>(
            tooltip: 'Sort documents',
            initialValue: _sortOption,
            onSelected: (option) => setState(() => _sortOption = option),
            icon: const Icon(Icons.sort_rounded),
            itemBuilder: (context) => DocumentSortOption.values
                .map(
                  (opt) => PopupMenuItem(
                    value: opt,
                    child: Row(
                      children: [
                        if (opt == _sortOption)
                          Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        else
                          const SizedBox(width: 18),
                        const SizedBox(width: 8),
                        Text(opt.label),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/upload'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Filter by name, tag, or description...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.clear_rounded),
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _selectedCategory == null &&
                      !_favoritesOnly &&
                      !_demoOnly &&
                      !_recentlyViewedOnly,
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = null;
                      _favoritesOnly = false;
                      _demoOnly = false;
                      _recentlyViewedOnly = false;
                    });
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  avatar: const Icon(Icons.star_rounded, size: 16),
                  label: const Text('Favorites'),
                  selected: _favoritesOnly,
                  onSelected: (v) => setState(() => _favoritesOnly = v),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  avatar: const Icon(Icons.science_outlined, size: 16),
                  label: const Text('Demo Only'),
                  selected: _demoOnly,
                  onSelected: (v) => setState(() => _demoOnly = v),
                ),
                const SizedBox(width: 8),
                ...DocumentCategory.values.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(cat.shortLabel),
                      selected: _selectedCategory == cat,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = selected ? cat : null;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: docsAsync.when(
              data: (allDocs) {
                final filtered = _filterAndSort(allDocs);
                if (filtered.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.folder_off_outlined,
                    title: 'No matching documents',
                    subtitle: allDocs.isEmpty
                        ? 'Add your first PDF, image, or Demo ID card.'
                        : 'Try clearing your search or category filters.',
                    actionLabel: allDocs.isEmpty ? 'Add Document' : null,
                    onAction:
                        allDocs.isEmpty ? () => context.push('/upload') : null,
                  );
                }

                if (_isGrid) {
                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.82,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final doc = filtered[index];
                      return DocumentCard(
                        document: doc,
                        isGrid: true,
                        onTap: () => context.push('/document/${doc.id}'),
                        onToggleFavorite: () => ref
                            .read(documentsProvider.notifier)
                            .toggleFavorite(doc),
                      );
                    },
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final doc = filtered[index];
                    return DocumentCard(
                      document: doc,
                      onTap: () => context.push('/document/${doc.id}'),
                      onToggleFavorite: () => ref
                          .read(documentsProvider.notifier)
                          .toggleFavorite(doc),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
