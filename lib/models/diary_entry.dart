class DiaryEntry {
  final String id;
  final String userId;
  final String imageUrl;
  final String imagePath;
  final String? note;
  final DateTime entryDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Optional: User profile data (from join)
  final String? userDisplayName;
  final String? userAvatarColor;

  DiaryEntry({
    required this.id,
    required this.userId,
    required this.imageUrl,
    required this.imagePath,
    this.note,
    required this.entryDate,
    required this.createdAt,
    required this.updatedAt,
    this.userDisplayName,
    this.userAvatarColor,
  });

  // From JSON (from Supabase)
  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      imageUrl: json['image_url'] as String,
      imagePath: json['image_path'] as String,
      note: json['note'] as String?,
      entryDate: DateTime.parse(json['entry_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      userDisplayName: json['profiles']?['display_name'] as String?,
      userAvatarColor: json['profiles']?['avatar_color'] as String?,
    );
  }

  // To JSON (to send to Supabase)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'image_url': imageUrl,
      'image_path': imagePath,
      'note': note,
      'entry_date': entryDate.toIso8601String().split('T')[0], // Date only
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // For insert (without id and timestamps)
  Map<String, dynamic> toInsertJson() {
    return {
      'user_id': userId,
      'image_url': imageUrl,
      'image_path': imagePath,
      'note': note,
      'entry_date': entryDate.toIso8601String().split('T')[0], // Date only
    };
  }

  // For update (only editable fields)
  Map<String, dynamic> toUpdateJson() {
    return {
      'note': note,
      'entry_date': entryDate.toIso8601String().split('T')[0],
    };
  }

  // Copy with
  DiaryEntry copyWith({
    String? id,
    String? userId,
    String? imageUrl,
    String? imagePath,
    String? note,
    DateTime? entryDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userDisplayName,
    String? userAvatarColor,
  }) {
    return DiaryEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      imageUrl: imageUrl ?? this.imageUrl,
      imagePath: imagePath ?? this.imagePath,
      note: note ?? this.note,
      entryDate: entryDate ?? this.entryDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userDisplayName: userDisplayName ?? this.userDisplayName,
      userAvatarColor: userAvatarColor ?? this.userAvatarColor,
    );
  }

  @override
  String toString() {
    return 'DiaryEntry(id: $id, userId: $userId, note: ${note?.substring(0, note!.length > 20 ? 20 : note!.length)}...)';
  }
}