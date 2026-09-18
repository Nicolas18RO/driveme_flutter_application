import 'package:drive_me_application_v02/core/constants/app_constants.dart';
import 'package:drive_me_application_v02/domain/entities/usuario.dart';

class Conductor extends Usuario {
  final bool isOnline;
  final double? currentLat;
  final double? currentLng;
  final String? vehicleModel;
  final String? vehiclePlate;
  final String? vehicleColor;
  final String? empresaTaxi;
  final String? numeroMovil;
  final double rating;
  final int totalRides;

  const Conductor({
    required super.uid,
    required super.email,
    super.displayName,
    super.telefono,
    super.role = UserRole.conductor,
    super.createdAt,
    super.tipoDocumento,
    super.numeroDocumento,
    super.photoUrl,
    this.isOnline = false,
    this.currentLat,
    this.currentLng,
    this.vehicleModel,
    this.vehiclePlate,
    this.vehicleColor = AppConstants.officialTaxiColor,
    this.empresaTaxi,
    this.numeroMovil,
    this.rating = 5.0,
    this.totalRides = 0,
  });

  @override
  Conductor copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? telefono,
    UserRole? role,
    DateTime? createdAt,
    String? tipoDocumento,
    String? numeroDocumento,
    String? photoUrl,
    bool? isOnline,
    double? currentLat,
    double? currentLng,
    String? vehicleModel,
    String? vehiclePlate,
    String? vehicleColor,
    String? empresaTaxi,
    String? numeroMovil,
    double? rating,
    int? totalRides,
  }) {
    return Conductor(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      telefono: telefono ?? this.telefono,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      tipoDocumento: tipoDocumento ?? this.tipoDocumento,
      numeroDocumento: numeroDocumento ?? this.numeroDocumento,
      photoUrl: photoUrl ?? this.photoUrl,
      isOnline: isOnline ?? this.isOnline,
      currentLat: currentLat ?? this.currentLat,
      currentLng: currentLng ?? this.currentLng,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      empresaTaxi: empresaTaxi ?? this.empresaTaxi,
      numeroMovil: numeroMovil ?? this.numeroMovil,
      rating: rating ?? this.rating,
      totalRides: totalRides ?? this.totalRides,
    );
  }
}
