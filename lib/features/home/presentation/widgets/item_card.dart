import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../items/data/models/item_model.dart';
import '../../../wishlist/providers/wishlist_provider.dart';

class ItemCard extends ConsumerWidget {
  final ItemModel item;
  final bool compact;

  const ItemCard({super.key, required this.item, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final isInWishlist = ref.watch(wishlistNotifierProvider
        .select((list) => list.any((e) => e.id == item.id)));

    final card = GestureDetector(
      onTap: () => context.push(
        '/category/${item.categoryId}/topic/${item.topicId}/item/${item.id}',
      ),
      child: SizedBox(
        width: compact ? 200 : double.infinity,
        child: Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: compact ? 4 / 3 : 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    item.thumbnailUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: item.thumbnailUrl,
                            fit: BoxFit.cover,
                          )
                        : ColoredBox(
                            color: colorScheme.surfaceContainerHighest),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () => ref
                            .read(wishlistNotifierProvider.notifier)
                            .toggle(item),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.4),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isInWishlist
                                ? Icons.bookmark
                                : Icons.bookmark_outline,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: _DifficultyPill(difficulty: item.difficulty),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.favorite_border,
                              size: 14,
                              color:
                                  colorScheme.onSurface.withValues(alpha: 0.5)),
                          const SizedBox(width: 4),
                          Text(
                            '${item.likeCount}',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          if (item.estimatedCostInr != null) ...[
                            const SizedBox(width: 12),
                            Icon(Icons.currency_rupee,
                                size: 14,
                                color: colorScheme.onSurface
                                    .withValues(alpha: 0.5)),
                            Text(
                              '${(item.estimatedCostInr! / 1000).toStringAsFixed(0)}k',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return card;
  }
}

class _DifficultyPill extends StatelessWidget {
  final Difficulty difficulty;

  const _DifficultyPill({required this.difficulty});

  Color _color() {
    switch (difficulty) {
      case Difficulty.easy:
        return Colors.green;
      case Difficulty.moderate:
        return Colors.orange;
      case Difficulty.challenging:
        return Colors.deepOrange;
      case Difficulty.epic:
        return Colors.red;
    }
  }

  String _label() {
    switch (difficulty) {
      case Difficulty.easy:
        return 'Easy';
      case Difficulty.moderate:
        return 'Moderate';
      case Difficulty.challenging:
        return 'Challenging';
      case Difficulty.epic:
        return 'Epic';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _color(),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        _label(),
        style: const TextStyle(
            color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
