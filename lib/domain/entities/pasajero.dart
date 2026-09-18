import 'package:drive_me_application_v02/domain/entities/usuario.dart';

class Pasajero extends Usuario {
  final double rating;
  final int totalRides;

  const Pasajero({
    required super.uid,
    required super.email,
    super.displayName,
    super.telefono,
    super.role = UserRole.pasajero,
    super.createdAt,
    super.tipoDocumento,
    super.numeroDocumento,
    super.photoUrl,
    this.rating = 5.0,
    this.totalRides = 0,
  });

  @override
  Pasajero copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? telefono,
    UserRole? role,
    DateTime? createdAt,
    String? tipoDocumento,
    String? numeroDocumento,
    String? photoUrl,
    double? rating,
    int? totalRides,
  }) {
    return Pasajero(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      telefono: telefono ?? this.telefono,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      tipoDocumento: tipoDocumento ?? this.tipoDocumento,
      numeroDocumento: numeroDocumento ?? this.numeroDocumento,
      photoUrl: photoUrl ?? this.photoUrl,
      rating: rating ?? this.rating,
      totalRides: totalRides ?? this.totalRides,
    );
  }
}

