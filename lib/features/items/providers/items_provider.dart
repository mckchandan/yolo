import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/item_model.dart';
import '../../../core/data/mock_data.dart';

final topicItemsProvider =
    FutureProvider.family<List<ItemModel>, (String, String)>((ref, args) async {
  final (categoryId, topicId) = args;
  await Future.delayed(const Duration(milliseconds: 300));
  return MockData.items
      .where((i) => i.categoryId == categoryId && i.topicId == topicId)
      .toList();
});

final itemDetailProvider =
    FutureProvider.family<ItemModel?, (String, String, String)>(
        (ref, args) async {
  final (categoryId, topicId, itemId) = args;
  await Future.delayed(const Duration(milliseconds: 200));
  try {
    return MockData.items.firstWhere(
      (i) =>
          i.categoryId == categoryId && i.topicId == topicId && i.id == itemId,
    );
  } catch (_) {
    return null;
  }
});

final forYouItemsProvider = FutureProvider<List<ItemModel>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 400));
  final items = [...MockData.items];
  items.sort((a, b) => b.likeCount.compareTo(a.likeCount));
  return items;
});

final trendingItemsProvider = FutureProvider<List<ItemModel>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 300));
  final items = [...MockData.items];
  items.sort((a, b) => b.likeCount.compareTo(a.likeCount));
  return items.take(5).toList();
});

final recentItemsProvider = FutureProvider<List<ItemModel>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 300));
  return MockData.items.reversed.take(5).toList();
});
