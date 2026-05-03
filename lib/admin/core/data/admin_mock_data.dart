import '../../../features/categories/data/models/category_model.dart';
import '../../../features/topics/data/models/topic_model.dart';
import '../../../features/items/data/models/item_model.dart';
import '../../../core/data/mock_data.dart';

// Admin-specific mock data that extends the user mock data
class AdminMockData {
  AdminMockData._();

  static List<CategoryModel> get categories => MockData.categories;

  static Map<String, List<TopicModel>> get topics => MockData.topics;

  static List<ItemModel> get items => MockData.items;

  static final dashboardStats = const _DashboardStats(
    totalUsers: 12847,
    premiumUsers: 1392,
    totalItems: 205,
    pendingSubmissions: 7,
  );

  static final weeklyUsers = [
    _ChartPoint('Mon', 820),
    _ChartPoint('Tue', 940),
    _ChartPoint('Wed', 1100),
    _ChartPoint('Thu', 890),
    _ChartPoint('Fri', 1230),
    _ChartPoint('Sat', 1540),
    _ChartPoint('Sun', 1420),
  ];

  static final weeklyCompletions = [
    _ChartPoint('Mon', 312),
    _ChartPoint('Tue', 428),
    _ChartPoint('Wed', 509),
    _ChartPoint('Thu', 380),
    _ChartPoint('Fri', 612),
    _ChartPoint('Sat', 748),
    _ChartPoint('Sun', 695),
  ];

  static final topItems = [
    _TopItem('Watch Sunrise at the Taj Mahal', 4320),
    _TopItem('Bungee Jump in Rishikesh', 1890),
    _TopItem('See the Northern Lights', 892),
    _TopItem('Trek to Everest Base Camp', 234),
    _TopItem('Scuba Dive Great Barrier Reef', 198),
    _TopItem('Safari in Serengeti', 176),
    _TopItem('Run a Marathon', 165),
    _TopItem('Learn to Surf', 143),
    _TopItem('Attend Burning Man', 121),
    _TopItem('Sky Dive', 98),
  ];

  static final submissions = [
    AdminSubmission(
      id: 'sub1',
      userId: 'user42',
      userDisplayName: 'Aryan Kapoor',
      title: 'Night trek to Roopkund Lake',
      description:
          'Trek to the skeleton lake at 5029m in Uttarakhand. A surreal experience '
          'especially during the night when the stars reflect on the frozen surface.',
      imageUrl:
          'https://images.unsplash.com/photo-1501854140801-50d01698950b?w=800',
      suggestedCategoryId: 'adventure',
      suggestedTopicId: 'mountains',
      status: SubmissionStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    AdminSubmission(
      id: 'sub2',
      userId: 'user91',
      userDisplayName: 'Priya Sharma',
      title: 'Eat at a Michelin-starred restaurant',
      description:
          'Splurge once in your life and experience the pinnacle of culinary art.',
      imageUrl:
          'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
      suggestedCategoryId: 'food',
      suggestedTopicId: null,
      status: SubmissionStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(hours: 8)),
    ),
    AdminSubmission(
      id: 'sub3',
      userId: 'user17',
      userDisplayName: 'Rahul Verma',
      title: 'See the Milky Way from Spiti Valley',
      description: 'Zero light pollution at 4500m. The sky comes alive.',
      imageUrl:
          'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
      suggestedCategoryId: 'travel',
      suggestedTopicId: 'india-wonders',
      status: SubmissionStatus.approved,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      reviewedAt: DateTime.now().subtract(const Duration(days: 1)),
      reviewedBy: 'admin@yolo.app',
    ),
    AdminSubmission(
      id: 'sub4',
      userId: 'user55',
      userDisplayName: 'Sneha Iyer',
      title: 'Build a rocket',
      description: 'Launch your own hobby rocket.',
      imageUrl: '',
      suggestedCategoryId: null,
      suggestedTopicId: null,
      status: SubmissionStatus.rejected,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      reviewedAt: DateTime.now().subtract(const Duration(days: 2)),
      reviewedBy: 'admin@yolo.app',
      reviewNotes: 'Out of scope for v1 catalog. Too niche.',
    ),
  ];

  static final users = [
    AdminUser(
        uid: 'user1',
        displayName: 'Aryan Kapoor',
        email: 'aryan@example.com',
        city: 'Mumbai',
        isPremium: true,
        doneCount: 38,
        savedCount: 92,
        score: 142.5),
    AdminUser(
        uid: 'user2',
        displayName: 'Priya Sharma',
        email: 'priya@example.com',
        city: 'Bangalore',
        isPremium: false,
        doneCount: 31,
        savedCount: 74,
        score: 128.3),
    AdminUser(
        uid: 'user3',
        displayName: 'Rahul Verma',
        email: 'rahul@example.com',
        city: 'Delhi',
        isPremium: true,
        doneCount: 29,
        savedCount: 61,
        score: 115.7),
    AdminUser(
        uid: 'user4',
        displayName: 'Sneha Iyer',
        email: 'sneha@example.com',
        city: 'Chennai',
        isPremium: false,
        doneCount: 24,
        savedCount: 55,
        score: 98.2),
    AdminUser(
        uid: 'user5',
        displayName: 'Vikram Singh',
        email: 'vikram@example.com',
        city: 'Jaipur',
        isPremium: false,
        doneCount: 21,
        savedCount: 48,
        score: 87.4),
  ];
}

class _DashboardStats {
  final int totalUsers;
  final int premiumUsers;
  final int totalItems;
  final int pendingSubmissions;
  const _DashboardStats({
    required this.totalUsers,
    required this.premiumUsers,
    required this.totalItems,
    required this.pendingSubmissions,
  });
}

class _ChartPoint {
  final String label;
  final double value;
  const _ChartPoint(this.label, this.value);
}

class _TopItem {
  final String title;
  final int completions;
  const _TopItem(this.title, this.completions);
}

enum SubmissionStatus { pending, approved, rejected }

class AdminSubmission {
  final String id;
  final String userId;
  final String userDisplayName;
  final String title;
  final String description;
  final String imageUrl;
  final String? suggestedCategoryId;
  final String? suggestedTopicId;
  final SubmissionStatus status;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final String? reviewedBy;
  final String? reviewNotes;

  const AdminSubmission({
    required this.id,
    required this.userId,
    required this.userDisplayName,
    required this.title,
    required this.description,
    required this.imageUrl,
    this.suggestedCategoryId,
    this.suggestedTopicId,
    required this.status,
    required this.createdAt,
    this.reviewedAt,
    this.reviewedBy,
    this.reviewNotes,
  });

  AdminSubmission copyWith(
          {SubmissionStatus? status,
          String? reviewNotes,
          String? reviewedBy}) =>
      AdminSubmission(
        id: id,
        userId: userId,
        userDisplayName: userDisplayName,
        title: title,
        description: description,
        imageUrl: imageUrl,
        suggestedCategoryId: suggestedCategoryId,
        suggestedTopicId: suggestedTopicId,
        status: status ?? this.status,
        createdAt: createdAt,
        reviewedAt: reviewedAt ?? (status != null ? DateTime.now() : null),
        reviewedBy: reviewedBy ?? this.reviewedBy,
        reviewNotes: reviewNotes ?? this.reviewNotes,
      );
}

class AdminUser {
  final String uid;
  final String displayName;
  final String email;
  final String city;
  final bool isPremium;
  final int doneCount;
  final int savedCount;
  final double score;

  const AdminUser({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.city,
    required this.isPremium,
    required this.doneCount,
    required this.savedCount,
    required this.score,
  });
}
