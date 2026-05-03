import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/category_model.dart';
import '../../../core/data/mock_data.dart';

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  // TODO: Replace with real Firestore query
  await Future.delayed(const Duration(milliseconds: 400));
  return MockData.categories.where((c) => c.isActive).toList();
});
