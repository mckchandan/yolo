import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/admin_providers.dart';
import '../../../shared/widgets/admin_widgets.dart';
import '../../../../features/items/data/models/item_model.dart';

class ItemsScreen extends ConsumerWidget {
  final String categoryId;
  final String topicId;
  const ItemsScreen(
      {super.key, required this.categoryId, required this.topicId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(adminItemsProvider((categoryId, topicId)));
    final categories = ref.watch(adminCategoriesProvider);
    final topics = ref.watch(adminTopicsProvider(categoryId));
    final cat = categories.firstWhere((c) => c.id == categoryId,
        orElse: () => categories.first);
    final topic = topics.firstWhere((t) => t.id == topicId,
        orElse: () =>
            topics.isNotEmpty ? topics.first : throw StateError('no topic'));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminBreadcrumb(crumbs: [
            (label: 'Categories', onTap: () => context.go('/admin/categories')),
            (
              label: cat.name,
              onTap: () => context.go('/admin/categories/$categoryId/topics')
            ),
            (label: topic.name, onTap: null),
          ]),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('Items',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => context.go(
                    '/admin/categories/$categoryId/topics/$topicId/items/new'),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('New Item'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: SizedBox(
              height: 520,
              child: DataTable2(
                columnSpacing: 16,
                horizontalMargin: 16,
                headingRowHeight: 44,
                dataRowHeight: 56,
                columns: const [
                  DataColumn2(label: Text('Title'), size: ColumnSize.L),
                  DataColumn2(label: Text('Difficulty'), size: ColumnSize.M),
                  DataColumn2(
                      label: Text('Completions'),
                      size: ColumnSize.S,
                      numeric: true),
                  DataColumn2(
                      label: Text('Rarity'), size: ColumnSize.S, numeric: true),
                  DataColumn2(label: Text('Active'), size: ColumnSize.S),
                  DataColumn2(label: Text('Actions'), size: ColumnSize.S),
                ],
                rows: items.map((item) {
                  return DataRow2(
                    cells: [
                      DataCell(Row(
                        children: [
                          if (item.thumbnailUrl.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Image.network(
                                item.thumbnailUrl,
                                width: 36,
                                height: 36,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.image, size: 36),
                              ),
                            ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(item.title,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500)),
                          ),
                        ],
                      )),
                      DataCell(_DifficultyBadge(item.difficulty)),
                      DataCell(Text('${item.completionCount}')),
                      DataCell(Text(item.rarityScore.toStringAsFixed(1))),
                      DataCell(AdminToggle(
                        value: item.isActive,
                        onChanged: (v) => ref
                            .read(adminItemsProvider((categoryId, topicId))
                                .notifier)
                            .update(_withActive(item, v)),
                      )),
                      DataCell(Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            tooltip: 'Edit',
                            onPressed: () => context.go(
                                '/admin/categories/$categoryId/topics/$topicId/items/${item.id}/edit'),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete_outline,
                                size: 18,
                                color: Theme.of(context).colorScheme.error),
                            tooltip: 'Delete',
                            onPressed: () => _confirmDelete(
                                context, ref, item.id, item.title),
                          ),
                        ],
                      )),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  ItemModel _withActive(ItemModel item, bool v) => ItemModel(
        id: item.id,
        categoryId: item.categoryId,
        topicId: item.topicId,
        title: item.title,
        description: item.description,
        imageUrls: item.imageUrls,
        thumbnailUrl: item.thumbnailUrl,
        tags: item.tags,
        difficulty: item.difficulty,
        estimatedCostInr: item.estimatedCostInr,
        estimatedDurationDays: item.estimatedDurationDays,
        location: item.location,
        likeCount: item.likeCount,
        completionCount: item.completionCount,
        saveCount: item.saveCount,
        rarityScore: item.rarityScore,
        isActive: v,
        createdBy: item.createdBy,
      );

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, String id, String title) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Delete "$title"? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      ref.read(adminItemsProvider((categoryId, topicId)).notifier).remove(id);
    }
  }
}

class _DifficultyBadge extends StatelessWidget {
  final Difficulty d;
  const _DifficultyBadge(this.d);

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (d) {
      Difficulty.easy => ('Easy', Colors.green[700]!),
      Difficulty.moderate => ('Moderate', Colors.orange[700]!),
      Difficulty.challenging => ('Challenging', Colors.deepOrange[700]!),
      Difficulty.epic => ('Epic', Colors.purple[700]!),
    };
    return StatusBadge(label: label, color: color);
  }
}
