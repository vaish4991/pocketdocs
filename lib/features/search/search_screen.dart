import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pocketdocs/core/constants/document_categories.dart';
import 'package:pocketdocs/core/providers/app_providers.dart';
import 'package:pocketdocs/core/widgets/document_card.dart';
import 'package:pocketdocs/core/widgets/empty_state_view.dart';
import 'package:pocketdocs/data/models/document_model.dart';

/// Screen 9: Search across document name, category, tags, and description.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';
  DocumentCategory? _categoryFilter;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<DocumentModel> _search(List<DocumentModel> docs) {
    final q = _query.trim().toLowerCase();
    return docs.where((doc) {
      if (_categoryFilter != null && doc.category != _categoryFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      return doc.title.toLowerCase().contains(q) ||
          doc.category.label.toLowerCase().contains(q) ||
          doc.description.toLowerCase().contains(q) ||
          doc.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  void _submitSearch(String value) {
    setState(() => _query = value);
    if (value.trim().isNotEmpty) {
      ref.read(recentSearchesProvider.notifier).addSearch(value.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final docsAsync = ref.watch(documentsProvider);
    final recentSearches = ref.watch(recentSearchesProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: _submitSearch,
              decoration: InputDecoration(
                hintText: 'Search name, category, tags, description...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.clear_rounded),
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  label: const Text('All Categories'),
                  selected: _categoryFilter == null,
                  onSelected: (_) => setState(() => _categoryFilter = null),
                ),
                const SizedBox(width: 8),
                ...DocumentCategory.values.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(c.shortLabel),
                      selected: _categoryFilter == c,
                      onSelected: (selected) {
                        setState(() => _categoryFilter = selected ? c : null);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_query.trim().isEmpty && recentSearches.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Searches',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.read(recentSearchesProvider.notifier).clear(),
                    child: const Text('Clear'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: recentSearches
                    .map(
                      (term) => ActionChip(
                        avatar: const Icon(Icons.history_rounded, size: 16),
                        label: Text(term),
                        onPressed: () {
                          _controller.text = term;
                          setState(() => _query = term);
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Expanded(
            child: docsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (docs) {
                final results = _search(docs);
                if (results.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'No matching documents',
                    subtitle: docs.isEmpty
                        ? 'Your wallet has no documents yet.'
                        : 'No documents matched "$_query". Try another keyword or filter.',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final doc = results[index];
                    return DocumentCard(
                      document: doc,
                      onTap: () {
                        if (_query.trim().isNotEmpty) {
                          ref
                              .read(recentSearchesProvider.notifier)
                              .addSearch(_query.trim());
                        }
                        context.push('/document/${doc.id}');
                      },
                      onToggleFavorite: () => ref
                          .read(documentsProvider.notifier)
                          .toggleFavorite(doc),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
