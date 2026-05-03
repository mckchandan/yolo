import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/custom_item_model.dart';

class CustomItemsNotifier extends Notifier<List<CustomItemModel>> {
  @override
  List<CustomItemModel> build() => [];

  void add(CustomItemModel item) {
    state = [...state, item];
  }

  void markDone(String id) {
    state = state.map((item) {
      if (item.id == id)
        return item.copyWith(isDone: true, doneAt: DateTime.now());
      return item;
    }).toList();
  }

  void delete(String id) {
    state = state.where((item) => item.id != id).toList();
  }
}

final customItemsNotifierProvider =
    NotifierProvider<CustomItemsNotifier, List<CustomItemModel>>(
        CustomItemsNotifier.new);
