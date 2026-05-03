enum Difficulty { easy, moderate, challenging, epic }

class ItemLocation {
  final String country;
  final String region;
  final double lat;
  final double lng;

  const ItemLocation({
    this.country = '',
    this.region = '',
    this.lat = 0.0,
    this.lng = 0.0,
  });
}

class ItemModel {
  final String id;
  final String categoryId;
  final String topicId;
  final String title;
  final String description;
  final List<String> imageUrls;
  final String thumbnailUrl;
  final List<String> tags;
  final Difficulty difficulty;
  final double? estimatedCostInr;
  final int? estimatedDurationDays;
  final ItemLocation? location;
  final int likeCount;
  final int completionCount;
  final int saveCount;
  final double rarityScore;
  final bool isActive;
  final String createdBy;

  const ItemModel({
    required this.id,
    required this.categoryId,
    required this.topicId,
    required this.title,
    this.description = '',
    this.imageUrls = const [],
    this.thumbnailUrl = '',
    this.tags = const [],
    this.difficulty = Difficulty.easy,
    this.estimatedCostInr,
    this.estimatedDurationDays,
    this.location,
    this.likeCount = 0,
    this.completionCount = 0,
    this.saveCount = 0,
    this.rarityScore = 1.0,
    this.isActive = true,
    this.createdBy = '',
  });

  String get itemPath => 'categories/$categoryId/topics/$topicId/items/$id';
}
