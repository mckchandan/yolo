class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String icon;
  final String coverImageUrl;
  final int order;
  final int itemCount;
  final bool isActive;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.icon = '',
    this.coverImageUrl = '',
    this.order = 0,
    this.itemCount = 0,
    this.isActive = true,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        slug: json['slug'] as String? ?? '',
        icon: json['icon'] as String? ?? '',
        coverImageUrl: json['coverImageUrl'] as String? ?? '',
        order: (json['order'] as num?)?.toInt() ?? 0,
        itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
        isActive: json['isActive'] as bool? ?? true,
      );
}
