import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../categories/providers/categories_provider.dart';
import '../../../items/providers/items_provider.dart';
import '../../../categories/data/models/category_model.dart';
import '../widgets/item_card.dart';
import '../widgets/section_header.dart';

class DiscoverTab extends ConsumerWidget {
  const DiscoverTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final forYouAsync = ref.watch(forYouItemsProvider);
    final trendingAsync = ref.watch(trendingItemsProvider);
    final recentAsync = ref.watch(recentItemsProvider);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: const Text('Good morning 👋'),
          actions: [
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.search),
              tooltip: 'Search',
            ),
          ],
        ),
        // For You
        SliverToBoxAdapter(
          child: SectionHeader(
            title: 'For You',
            onSeeAll: () {},
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 220,
            child: forYouAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (items) => ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) => ItemCard(
                  item: items[i],
                  compact: true,
                ).animate().fadeIn(delay: (i * 60).ms),
              ),
            ),
          ),
        ),
        // Categories
        SliverToBoxAdapter(
          child: SectionHeader(title: 'Categories', onSeeAll: () {}),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 140,
            child: categoriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (cats) => ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: cats.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) => _CategoryChip(category: cats[i])
                    .animate()
                    .slideX(begin: 0.2, delay: (i * 50).ms),
              ),
            ),
          ),
        ),
        // Trending
        SliverToBoxAdapter(
          child: SectionHeader(title: 'Trending This Week', onSeeAll: () {}),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 220,
            child: trendingAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (items) => ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) => ItemCard(
                  item: items[i],
                  compact: true,
                ),
              ),
            ),
          ),
        ),
        // Recently Added
        SliverToBoxAdapter(
          child: SectionHeader(title: 'Recently Added', onSeeAll: () {}),
        ),
        recentAsync.when(
          loading: () => const SliverToBoxAdapter(
              child: Center(child: CircularProgressIndicator())),
          error: (e, _) =>
              SliverToBoxAdapter(child: Center(child: Text('Error: $e'))),
          data: (items) => SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) =>
                  ItemCard(item: items[i]).animate().fadeIn(delay: (i * 80).ms),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final CategoryModel category;

  const _CategoryChip({required this.category});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(
        '/category/${category.id}',
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 120,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: category.coverImageUrl,
                fit: BoxFit.cover,
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 10,
                left: 8,
                right: 8,
                child: Text(
                  category.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
