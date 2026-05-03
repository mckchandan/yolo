class DoneItemModel {
  final String id;
  final String itemPath;
  final String title;
  final String thumbnailUrl;
  final double rarityScoreAtCompletion;
  final DateTime? doneAt;

  const DoneItemModel({
    required this.id,
    required this.itemPath,
    required this.title,
    this.thumbnailUrl = '',
    this.rarityScoreAtCompletion = 1.0,
    this.doneAt,
  });
}
