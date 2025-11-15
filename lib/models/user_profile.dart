class UserProfile {
  final String id;
  final String username;
  final String displayName;
  final String avatarColor;
  final String? partnerId;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfile({
    required this.id,
    required this.username,
    required this.displayName,
    required this.avatarColor,
    this.partnerId,
    required this.createdAt,
    required this.updatedAt,
  });

  // From JSON (from Supabase)
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      username: json['username'] as String,
      displayName: json['display_name'] as String,
      avatarColor: json['avatar_color'] as String? ?? '#FF6B6B',
      partnerId: json['partner_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  // To JSON (to send to Supabase)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'display_name': displayName,
      'avatar_color': avatarColor,
      'partner_id': partnerId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // For insert (without timestamps)
  Map<String, dynamic> toInsertJson() {
    return {
      'id': id,
      'username': username,
      'display_name': displayName,
      'avatar_color': avatarColor,
      'partner_id': partnerId,
    };
  }

  // Copy with
  UserProfile copyWith({
    String? id,
    String? username,
    String? displayName,
    String? avatarColor,
    String? partnerId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarColor: avatarColor ?? this.avatarColor,
      partnerId: partnerId ?? this.partnerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'UserProfile(id: $id, username: $username, displayName: $displayName)';
  }
}