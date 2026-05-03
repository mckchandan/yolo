import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/admin_mock_data.dart';
import '../../../features/categories/data/models/category_model.dart';
import '../../../features/topics/data/models/topic_model.dart';
import '../../../features/items/data/models/item_model.dart';

// ── Categories ────────────────────────────────────────────────────────────────

class AdminCategoriesNotifier extends Notifier<List<CategoryModel>> {
  @override
  List<CategoryModel> build() => AdminMockData.categories.toList();

  void add(CategoryModel c) => state = [...state, c];

  void update(CategoryModel updated) {
    state = state.map((c) => c.id == updated.id ? updated : c).toList();
  }

  void remove(String id) => state = state.where((c) => c.id != id).toList();

  void reorder(int oldIndex, int newIndex) {
    final list = [...state];
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    state = list;
  }
}

final adminCategoriesProvider =
    NotifierProvider<AdminCategoriesNotifier, List<CategoryModel>>(
        AdminCategoriesNotifier.new);

// ── Topics ────────────────────────────────────────────────────────────────────

class AdminTopicsNotifier extends FamilyNotifier<List<TopicModel>, String> {
  @override
  List<TopicModel> build(String categoryId) =>
      AdminMockData.topics[categoryId] ?? [];

  void add(TopicModel t) => state = [...state, t];

  void update(TopicModel updated) {
    state = state.map((t) => t.id == updated.id ? updated : t).toList();
  }

  void remove(String id) => state = state.where((t) => t.id != id).toList();

  void togglePremium(String id) {
    state = state.map((t) {
      if (t.id == id) {
        return TopicModel(
          id: t.id,
          categoryId: t.categoryId,
          name: t.name,
          description: t.description,
          coverImageUrl: t.coverImageUrl,
          isPremium: !t.isPremium,
          order: t.order,
          itemCount: t.itemCount,
          isActive: t.isActive,
        ); // Note: TopicModel has no slug field
      }
      return t;
    }).toList();
  }
}

final adminTopicsProvider =
    NotifierProviderFamily<AdminTopicsNotifier, List<TopicModel>, String>(
        AdminTopicsNotifier.new);

// ── Items ─────────────────────────────────────────────────────────────────────

class AdminItemsNotifier
    extends FamilyNotifier<List<ItemModel>, (String, String)> {
  @override
  List<ItemModel> build((String, String) arg) {
    final (catId, topicId) = arg;
    return AdminMockData.items
        .where((i) => i.categoryId == catId && i.topicId == topicId)
        .toList();
  }

  void add(ItemModel item) => state = [...state, item];

  void update(ItemModel updated) {
    state = state.map((i) => i.id == updated.id ? updated : i).toList();
  }

  void remove(String id) => state = state.where((i) => i.id != id).toList();
}

final adminItemsProvider = NotifierProviderFamily<AdminItemsNotifier,
    List<ItemModel>, (String, String)>(AdminItemsNotifier.new);

// ── Submissions ───────────────────────────────────────────────────────────────

class AdminSubmissionsNotifier extends Notifier<List<AdminSubmission>> {
  @override
  List<AdminSubmission> build() => AdminMockData.submissions.toList();

  void approve(String id, {required String reviewedBy}) {
    state = state.map((s) {
      if (s.id == id) {
        return s.copyWith(
          status: SubmissionStatus.approved,
          reviewedBy: reviewedBy,
        );
      }
      return s;
    }).toList();
  }

  void reject(String id, {required String notes, required String reviewedBy}) {
    state = state.map((s) {
      if (s.id == id) {
        return s.copyWith(
          status: SubmissionStatus.rejected,
          reviewNotes: notes,
          reviewedBy: reviewedBy,
        );
      }
      return s;
    }).toList();
  }
}

final adminSubmissionsProvider =
    NotifierProvider<AdminSubmissionsNotifier, List<AdminSubmission>>(
        AdminSubmissionsNotifier.new);

// ── Users ─────────────────────────────────────────────────────────────────────

final adminUsersProvider =
    Provider<List<AdminUser>>((ref) => AdminMockData.users);

final adminUserSearchProvider = StateProvider<String>((ref) => '');

final filteredUsersProvider = Provider<List<AdminUser>>((ref) {
  final query = ref.watch(adminUserSearchProvider).toLowerCase();
  final users = ref.watch(adminUsersProvider);
  if (query.isEmpty) return users;
  return users
      .where((u) =>
          u.displayName.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query))
      .toList();
});
