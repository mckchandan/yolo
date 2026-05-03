class WishlistItemModel {
  final String id;
  final String itemPath;
  final String title;
  final String thumbnailUrl;
  final DateTime? savedAt;

  const WishlistItemModel({
    required this.id,
    required this.itemPath,
    required this.title,
    this.thumbnailUrl = '',
    this.savedAt,
  });
}
