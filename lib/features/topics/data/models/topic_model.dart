class TopicModel {
  final String id;
  final String categoryId;
  final String name;
  final String description;
  final String coverImageUrl;
  final bool isPremium;
  final int order;
  final int itemCount;
  final bool isActive;

  const TopicModel({
    required this.id,
    required this.categoryId,
    required this.name,
    this.description = '',
    this.coverImageUrl = '',
    this.isPremium = false,
    this.order = 0,
    this.itemCount = 0,
    this.isActive = true,
  });

  factory TopicModel.fromJson(Map<String, dynamic> json) => TopicModel(
        id: json['id'] as String? ?? '',
        categoryId: json['categoryId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        coverImageUrl: json['coverImageUrl'] as String? ?? '',
        isPremium: json['isPremium'] as bool? ?? false,
        order: (json['order'] as num?)?.toInt() ?? 0,
        itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
        isActive: json['isActive'] as bool? ?? true,
      );
}
