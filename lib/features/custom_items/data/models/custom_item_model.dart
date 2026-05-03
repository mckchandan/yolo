enum ModerationStatus { none, pending, approved, rejected }

class CustomItemModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final bool isDone;
  final bool submittedToCommunity;
  final ModerationStatus moderationStatus;
  final DateTime? createdAt;
  final DateTime? doneAt;

  const CustomItemModel({
    required this.id,
    required this.title,
    this.description = '',
    this.imageUrl = '',
    this.isDone = false,
    this.submittedToCommunity = false,
    this.moderationStatus = ModerationStatus.none,
    this.createdAt,
    this.doneAt,
  });

  CustomItemModel copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    bool? isDone,
    bool? submittedToCommunity,
    ModerationStatus? moderationStatus,
    DateTime? createdAt,
    DateTime? doneAt,
  }) {
    return CustomItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      isDone: isDone ?? this.isDone,
      submittedToCommunity: submittedToCommunity ?? this.submittedToCommunity,
      moderationStatus: moderationStatus ?? this.moderationStatus,
      createdAt: createdAt ?? this.createdAt,
      doneAt: doneAt ?? this.doneAt,
    );
  }
}
