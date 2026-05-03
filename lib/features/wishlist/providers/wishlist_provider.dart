import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/wishlist_item_model.dart';
import '../../items/data/models/item_model.dart';

class WishlistNotifier extends Notifier<List<WishlistItemModel>> {
  @override
  List<WishlistItemModel> build() => [];

  bool isInWishlist(String itemId) => state.any((e) => e.id == itemId);

  void toggle(ItemModel item) {
    if (isInWishlist(item.id)) {
      state = state.where((e) => e.id != item.id).toList();
    } else {
      state = [
        ...state,
        WishlistItemModel(
          id: item.id,
          itemPath: item.itemPath,
          title: item.title,
          thumbnailUrl: item.thumbnailUrl,
          savedAt: DateTime.now(),
        ),
      ];
    }
  }

  void remove(String itemId) {
    state = state.where((e) => e.id != itemId).toList();
  }
}

final wishlistNotifierProvider =
    NotifierProvider<WishlistNotifier, List<WishlistItemModel>>(
        WishlistNotifier.new);
