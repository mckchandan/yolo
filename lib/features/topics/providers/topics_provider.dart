import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/topic_model.dart';
import '../../../core/data/mock_data.dart';

final topicsProvider =
    FutureProvider.family<List<TopicModel>, String>((ref, categoryId) async {
  await Future.delayed(const Duration(milliseconds: 300));
  return MockData.topics[categoryId] ?? [];
});
