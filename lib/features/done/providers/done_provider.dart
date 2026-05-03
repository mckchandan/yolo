import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/done_item_model.dart';
import '../../items/data/models/item_model.dart';

class DoneNotifier extends Notifier<List<DoneItemModel>> {
  @override
  List<DoneItemModel> build() => [];

  bool isDone(String itemId) => state.any((e) => e.id == itemId);

  void markDone(ItemModel item) {
    if (!isDone(item.id)) {
      state = [
        ...state,
        DoneItemModel(
          id: item.id,
          itemPath: item.itemPath,
          title: item.title,
          thumbnailUrl: item.thumbnailUrl,
          rarityScoreAtCompletion: item.rarityScore,
          doneAt: DateTime.now(),
        ),
      ];
    }
  }
}

final doneNotifierProvider =
    NotifierProvider<DoneNotifier, List<DoneItemModel>>(DoneNotifier.new);
