/// Local user profile (no government ID required).
class ProfileModel {
  const ProfileModel({
    required this.id,
    required this.displayName,
    this.email,
    this.profileImagePath,
    required this.createdAt,
  });

  final int id;
  final String displayName;
  final String? email;
  final String? profileImagePath;
  final DateTime createdAt;

  ProfileModel copyWith({
    int? id,
    String? displayName,
    String? email,
    String? profileImagePath,
    DateTime? createdAt,
    bool clearEmail = false,
    bool clearProfileImage = false,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      email: clearEmail ? null : (email ?? this.email),
      profileImagePath: clearProfileImage
          ? null
          : (profileImagePath ?? this.profileImagePath),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'display_name': displayName,
      'email': email,
      'profile_image_path': profileImagePath,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory ProfileModel.fromMap(Map<String, Object?> map) {
    return ProfileModel(
      id: map['id'] as int,
      displayName: map['display_name'] as String,
      email: map['email'] as String?,
      profileImagePath: map['profile_image_path'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }
}
