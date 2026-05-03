import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../topics/providers/topics_provider.dart';
import '../../../topics/data/models/topic_model.dart';
import '../../providers/categories_provider.dart';
import '../../../../core/routing/app_router.dart';

class CategoryDetailScreen extends ConsumerWidget {
  final String categoryId;

  const CategoryDetailScreen({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final topicsAsync = ref.watch(topicsProvider(categoryId));

    final category = categoriesAsync.valueOrNull?.firstWhere(
        (c) => c.id == categoryId,
        orElse: () => throw Exception());

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            expandedHeight: 240,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(category?.name ?? ''),
              background: category?.coverImageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: category!.coverImageUrl,
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
          ),
          topicsAsync.when(
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverFillRemaining(
              child: Center(child: Text('Error: $e')),
            ),
            data: (topics) => SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList.separated(
                itemCount: topics.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) => _TopicCard(topic: topics[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  final TopicModel topic;

  const _TopicCard({required this.topic});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () {
        if (topic.isPremium) {
          context.push(AppRoutes.paywall);
        } else {
          context.push('/category/${topic.categoryId}/topic/${topic.id}');
        }
      },
      child: Card(
        child: SizedBox(
          height: 140,
          child: Row(
            children: [
              if (topic.coverImageUrl.isNotEmpty)
                SizedBox(
                  width: 120,
                  child: CachedNetworkImage(
                    imageUrl: topic.coverImageUrl,
                    fit: BoxFit.cover,
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              topic.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          if (topic.isPremium)
                            const Icon(Icons.lock_rounded,
                                size: 16, color: Colors.amber),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        topic.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color:
                                  colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${topic.itemCount} experiences',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: colorScheme.primary,
                            ),
                      ),
                    ],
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
