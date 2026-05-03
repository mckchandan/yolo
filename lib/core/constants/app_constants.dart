/// Firestore collection paths
class FirestorePaths {
  FirestorePaths._();

  static const categories = 'categories';
  static const admins = 'admins';
  static const leaderboards = 'leaderboards';
  static const communitySubmissions = 'communitySubmissions';

  static String topics(String categoryId) => 'categories/$categoryId/topics';

  static String items(String categoryId, String topicId) =>
      'categories/$categoryId/topics/$topicId/items';

  static String userDoc(String uid) => 'users/$uid';
  static String wishlist(String uid) => 'users/$uid/wishlist';
  static String done(String uid) => 'users/$uid/done';
  static String likes(String uid) => 'users/$uid/likes';
  static String customItems(String uid) => 'users/$uid/customItems';

  static String leaderboardEntries(String boardKey) =>
      'leaderboards/$boardKey/entries';
}

/// Shared constant values
class AppConstants {
  AppConstants._();

  static const appName = 'YOLO';
  static const seedColorHex = 0xFFFF6B35;

  // Leaderboard
  static const globalLeaderboardKey = 'global';

  // Scoring
  static const maxRarityScore = 5.0;
  static const minRarityScore = 0.1;

  // Personalization weights
  static const tagOverlapWeight = 0.6;
  static const likeCountWeight = 0.4;
}

/// Asset paths
class AppAssets {
  AppAssets._();

  static const onboarding1 = 'assets/illustrations/onboarding_1.svg';
  static const onboarding2 = 'assets/illustrations/onboarding_2.svg';
  static const onboarding3 = 'assets/illustrations/onboarding_3.svg';
  static const emptyWishlist = 'assets/illustrations/empty_wishlist.svg';
  static const emptyDone = 'assets/illustrations/empty_done.svg';
}
