import 'package:flutter_riverpod/flutter_riverpod.dart';

class LikesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  bool isLiked(String itemId) => state.contains(itemId);

  void toggle(String itemId) {
    if (isLiked(itemId)) {
      state = {...state}..remove(itemId);
    } else {
      state = {...state, itemId};
    }
  }
}

final likesNotifierProvider =
    NotifierProvider<LikesNotifier, Set<String>>(LikesNotifier.new);
