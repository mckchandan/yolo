class LeaderboardEntryModel {
  final String uid;
  final String displayName;
  final String photoUrl;
  final String city;
  final String country;
  final double score;
  final int doneCount;

  const LeaderboardEntryModel({
    required this.uid,
    required this.displayName,
    this.photoUrl = '',
    this.city = '',
    this.country = '',
    this.score = 0.0,
    this.doneCount = 0,
  });
}
