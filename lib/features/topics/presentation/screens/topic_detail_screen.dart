import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../items/providers/items_provider.dart';
import '../../../items/data/models/item_model.dart';
import '../../../wishlist/providers/wishlist_provider.dart';

class TopicDetailScreen extends ConsumerStatefulWidget {
  final String categoryId;
  final String topicId;

  const TopicDetailScreen(
      {super.key, required this.categoryId, required this.topicId});

  @override
  ConsumerState<TopicDetailScreen> createState() => _TopicDetailScreenState();
}

class _TopicDetailScreenState extends ConsumerState<TopicDetailScreen> {
  Difficulty? _filterDifficulty;

  @override
  Widget build(BuildContext context) {
    final itemsAsync =
        ref.watch(topicItemsProvider((widget.categoryId, widget.topicId)));

    return Scaffold(
      appBar: AppBar(title: const Text('Experiences')),
      body: Column(
        children: [
          // Filter chips
          SizedBox(
            height: 50,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: [
                const SizedBox(width: 4),
                FilterChip(
                  label: const Text('All'),
                  selected: _filterDifficulty == null,
                  onSelected: (_) => setState(() => _filterDifficulty = null),
                ),
                const SizedBox(width: 8),
                ...Difficulty.values.map(
                  (d) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label:
                          Text(d.name[0].toUpperCase() + d.name.substring(1)),
                      selected: _filterDifficulty == d,
                      onSelected: (_) => setState(() => _filterDifficulty = d),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (items) {
                final filtered = _filterDifficulty == null
                    ? items
                    : items
                        .where((i) => i.difficulty == _filterDifficulty)
                        .toList();
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _ItemListTile(item: filtered[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemListTile extends ConsumerWidget {
  final ItemModel item;

  const _ItemListTile({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isInWishlist = ref.watch(wishlistNotifierProvider
        .select((list) => list.any((e) => e.id == item.id)));
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => context.push(
          '/category/${item.categoryId}/topic/${item.topicId}/item/${item.id}'),
      child: Card(
        child: Row(
          children: [
            if (item.thumbnailUrl.isNotEmpty)
              ClipRRect(
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16)),
                child: CachedNetworkImage(
                  imageUrl: item.thumbnailUrl,
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.favorite_border,
                            size: 14,
                            color:
                                colorScheme.onSurface.withValues(alpha: 0.5)),
                        const SizedBox(width: 4),
                        Text('${item.likeCount}',
                            style: Theme.of(context).textTheme.labelSmall),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              onPressed: () =>
                  ref.read(wishlistNotifierProvider.notifier).toggle(item),
              icon: Icon(
                isInWishlist ? Icons.bookmark : Icons.bookmark_outline,
                color: isInWishlist ? colorScheme.primary : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
