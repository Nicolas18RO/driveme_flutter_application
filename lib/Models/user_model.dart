enum UserRole {
  conductor,
  usuario,
}

extension UserRoleExtension on UserRole {
  String toValue() {
    switch (this) {
      case UserRole.conductor:
        return 'conductor';
      case UserRole.usuario:
        return 'usuario';
    }
  }

  static UserRole fromValue(String? value) {
    if (value == 'conductor') {
      return UserRole.conductor;
    }
    return UserRole.usuario;
  }
}

class UserModel {
  final String uid;
  final String email;
  final UserRole role;
  final String? displayName;
  final DateTime? createdAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    this.displayName,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'role': role.toValue(),
      'displayName': displayName,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      uid: id,
      email: map['email'] as String? ?? '',
      role: UserRoleExtension.fromValue(map['role'] as String?),
      displayName: map['displayName'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
    );
  }
}
