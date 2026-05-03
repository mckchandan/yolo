class UserStats {
  final int doneCount;
  final int savedCount;
  final int likedCount;
  final int customCount;
  final double totalScore;

  const UserStats({
    this.doneCount = 0,
    this.savedCount = 0,
    this.likedCount = 0,
    this.customCount = 0,
    this.totalScore = 0.0,
  });
}

class UserModel {
  final String uid;
  final String displayName;
  final String email;
  final String photoUrl;
  final String city;
  final String country;
  final List<String> interests;
  final DateTime? dob;
  final String lifeStage;
  final bool isPremium;
  final DateTime? premiumUntil;
  final UserStats stats;

  const UserModel({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl = '',
    this.city = '',
    this.country = '',
    this.interests = const [],
    this.dob,
    this.lifeStage = '',
    this.isPremium = false,
    this.premiumUntil,
    this.stats = const UserStats(),
  });
}
