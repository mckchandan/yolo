import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../wishlist/providers/wishlist_provider.dart';
import '../../../custom_items/providers/custom_items_provider.dart';
import '../../../../../core/routing/app_router.dart';

class WishlistTab extends ConsumerWidget {
  const WishlistTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(wishlistNotifierProvider);
    final customItems = ref.watch(customItemsNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.customItemForm),
        icon: const Icon(Icons.add),
        label: const Text('Add your own'),
      ),
      body: wishlist.isEmpty && customItems.isEmpty
          ? const _EmptyWishlist()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              children: [
                if (customItems.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'My Ideas',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  ...customItems.map((item) => ListTile(
                        title: Text(item.title),
                        subtitle: item.description.isNotEmpty
                            ? Text(item.description,
                                maxLines: 1, overflow: TextOverflow.ellipsis)
                            : null,
                        leading: const Icon(Icons.lightbulb_outline),
                        trailing: Checkbox(
                          value: item.isDone,
                          onChanged: (_) => ref
                              .read(customItemsNotifierProvider.notifier)
                              .markDone(item.id),
                        ),
                      )),
                  const Divider(height: 24),
                ],
                if (wishlist.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Saved',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  ...wishlist.map(
                    (item) => Dismissible(
                      key: Key(item.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        color: Theme.of(context).colorScheme.error,
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => ref
                          .read(wishlistNotifierProvider.notifier)
                          .remove(item.id),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: item.thumbnailUrl.isNotEmpty
                              ? Image.network(item.thumbnailUrl,
                                  width: 56, height: 56, fit: BoxFit.cover)
                              : const SizedBox(
                                  width: 56,
                                  height: 56,
                                  child: Icon(Icons.image_outlined)),
                        ),
                        title: Text(item.title),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _EmptyWishlist extends StatelessWidget {
  const _EmptyWishlist();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bookmark_border,
              size: 80,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text('Nothing saved yet',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Tap the bookmark icon on any experience\nto save it here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
