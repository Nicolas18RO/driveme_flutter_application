enum UserRole {
  pasajero,
  conductor,
}

extension UserRoleX on UserRole {
  String toValue() {
    switch (this) {
      case UserRole.conductor:
        return 'conductor';
      case UserRole.pasajero:
        return 'pasajero';
    }
  }

  static UserRole fromValue(String? value) {
    if (value == 'conductor') {
      return UserRole.conductor;
    }
    return UserRole.pasajero;
  }
}

class Usuario {
  final String uid;
  final String email;
  final String? displayName;
  final String? telefono;
  final UserRole role;
  final DateTime? createdAt;
  final String? tipoDocumento;
  final String? numeroDocumento;
  final String? photoUrl;

  const Usuario({
    required this.uid,
    required this.email,
    this.displayName,
    this.telefono,
    required this.role,
    this.createdAt,
    this.tipoDocumento,
    this.numeroDocumento,
    this.photoUrl,
  });

  bool get isConductor => role == UserRole.conductor;
  bool get isPasajero => role == UserRole.pasajero;

  Usuario copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? telefono,
    UserRole? role,
    DateTime? createdAt,
    String? tipoDocumento,
    String? numeroDocumento,
    String? photoUrl,
  }) {
    return Usuario(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      telefono: telefono ?? this.telefono,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      tipoDocumento: tipoDocumento ?? this.tipoDocumento,
      numeroDocumento: numeroDocumento ?? this.numeroDocumento,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
