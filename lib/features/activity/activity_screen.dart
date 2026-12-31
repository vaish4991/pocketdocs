import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketdocs/core/providers/app_providers.dart';
import 'package:pocketdocs/core/utils/formatters.dart';
import 'package:pocketdocs/core/widgets/empty_state_view.dart';
import 'package:pocketdocs/data/models/activity_model.dart';

/// Screen 10: Locally recorded Activity log.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  (IconData, Color) _iconFor(ActivityType type) {
    return switch (type) {
      ActivityType.added => (Icons.add_circle_outline_rounded, const Color(0xFF0D9488)),
      ActivityType.renamed => (Icons.edit_outlined, const Color(0xFF0284C7)),
      ActivityType.viewed => (Icons.visibility_outlined, const Color(0xFF1D4ED8)),
      ActivityType.deleted => (Icons.delete_outline_rounded, const Color(0xFFDC2626)),
      ActivityType.favorited => (Icons.star_rounded, const Color(0xFFD97706)),
      ActivityType.unfavorited => (Icons.star_outline_rounded, const Color(0xFF64748B)),
      ActivityType.categoryChanged => (Icons.folder_open_rounded, const Color(0xFF7C3AED)),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activityAsync = ref.watch(activityNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          IconButton(
            tooltip: 'Clear Activity',
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Clear Activity Log?'),
                  content: const Text(
                    'This will remove all locally recorded activity history.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Clear'),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                await ref.read(activityNotifierProvider.notifier).clearAll();
              }
            },
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: activityAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyStateView(
              icon: Icons.history_toggle_off_rounded,
              title: 'No recent activity',
              subtitle:
                  'Actions like adding, viewing, renaming, or favoriting documents will appear here.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              final (icon, color) = _iconFor(item.activityType);
              return Card(
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  title: Text(
                    item.description,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${item.activityType.label} • ${Formatters.relativeTime(item.timestamp)}',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
