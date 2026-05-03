import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../providers/items_provider.dart';
import '../../providers/likes_provider.dart';
import '../../../wishlist/providers/wishlist_provider.dart';
import '../../../done/providers/done_provider.dart';
import '../../data/models/item_model.dart';

class ItemDetailScreen extends ConsumerWidget {
  final String categoryId;
  final String topicId;
  final String itemId;

  const ItemDetailScreen({
    super.key,
    required this.categoryId,
    required this.topicId,
    required this.itemId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemAsync =
        ref.watch(itemDetailProvider((categoryId, topicId, itemId)));

    return itemAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (item) {
        if (item == null) {
          return const Scaffold(
              body: Center(child: Text('Experience not found')));
        }
        return _ItemDetailBody(item: item);
      },
    );
  }
}

class _ItemDetailBody extends ConsumerWidget {
  final ItemModel item;

  const _ItemDetailBody({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final isLiked =
        ref.watch(likesNotifierProvider.select((s) => s.contains(item.id)));
    final isInWishlist = ref.watch(wishlistNotifierProvider
        .select((list) => list.any((e) => e.id == item.id)));
    final isDone = ref.watch(doneNotifierProvider
        .select((list) => list.any((e) => e.id == item.id)));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            expandedHeight: 300,
            flexibleSpace: FlexibleSpaceBar(
              background: item.imageUrls.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: item.imageUrls.first,
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontFamily: 'Fraunces',
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
                // Meta row
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _MetaChip(
                      icon: Icons.bar_chart,
                      label: item.difficulty.name[0].toUpperCase() +
                          item.difficulty.name.substring(1),
                    ),
                    if (item.estimatedCostInr != null)
                      _MetaChip(
                        icon: Icons.currency_rupee,
                        label:
                            '${(item.estimatedCostInr! / 1000).toStringAsFixed(0)}k',
                      ),
                    if (item.estimatedDurationDays != null)
                      _MetaChip(
                        icon: Icons.calendar_today,
                        label: '${item.estimatedDurationDays} days',
                      ),
                    if (item.location != null)
                      _MetaChip(
                        icon: Icons.location_on_outlined,
                        label: item.location!.country,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                // Description (Markdown)
                MarkdownBody(
                  data: item.description,
                  styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)),
                ),
                const SizedBox(height: 16),
                // Tags
                if (item.tags.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: item.tags
                        .map((tag) => Chip(label: Text('#$tag')))
                        .toList(),
                  ),
                const SizedBox(height: 16),
                // Social proof
                Text(
                  '${item.completionCount} people have done this',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              // Like
              IconButton.filledTonal(
                onPressed: () =>
                    ref.read(likesNotifierProvider.notifier).toggle(item.id),
                icon: Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: isLiked ? colorScheme.error : null,
                ),
                tooltip: 'Like',
              ),
              const SizedBox(width: 8),
              // Save
              IconButton.filledTonal(
                onPressed: () =>
                    ref.read(wishlistNotifierProvider.notifier).toggle(item),
                icon: Icon(
                  isInWishlist ? Icons.bookmark : Icons.bookmark_outline,
                  color: isInWishlist ? colorScheme.primary : null,
                ),
                tooltip: 'Save to wishlist',
              ),
              const SizedBox(width: 12),
              // Done CTA
              Expanded(
                child: isDone
                    ? FilledButton.icon(
                        onPressed: null,
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Done!'),
                      )
                    : FilledButton.icon(
                        onPressed: () => ref
                            .read(doneNotifierProvider.notifier)
                            .markDone(item),
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Mark as Done'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}
