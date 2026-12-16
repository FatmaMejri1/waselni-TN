enum UserRole { passenger, admin }

class UserModel {
  final String id;
  final String displayName;
  final String email;
  final UserRole role;
  final int reputation;
  final bool isActive;
  final String? fcmToken;

  const UserModel({
    required this.id,
    required this.displayName,
    required this.email,
    this.role = UserRole.passenger,
    this.reputation = 0,
    this.isActive = true,
    this.fcmToken,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'displayName': displayName,
      'email': email,
      'role': role.name,
      'reputation': reputation,
      'isActive': isActive,
      if (fcmToken != null) 'fcmToken': fcmToken,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, {String? documentId}) {
    final roleName = map['role'] is String
        ? (map['role'] as String).trim().toLowerCase()
        : '';
    final displayName = map['displayName'] is String
        ? map['displayName'] as String
        : map['name'] is String
        ? map['name'] as String
        : '';

    return UserModel(
      id: documentId ?? (map['id'] is String ? map['id'] as String : ''),
      displayName: displayName,
      email: map['email'] as String? ?? '',
      role: UserRole.values.firstWhere(
        (role) => role.name == roleName,
        orElse: () => UserRole.passenger,
      ),
      reputation: (map['reputation'] as num?)?.toInt() ?? 0,
      isActive: map['isActive'] as bool? ?? true,
      fcmToken: map['fcmToken'] as String?,
    );
  }
}
