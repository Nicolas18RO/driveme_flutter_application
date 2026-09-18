import 'package:drive_me_application_v02/core/constants/app_constants.dart';
import 'package:drive_me_application_v02/domain/entities/conductor.dart';
import 'package:drive_me_application_v02/domain/entities/pasajero.dart';
import 'package:drive_me_application_v02/domain/entities/usuario.dart';

class UsuarioModel extends Usuario {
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

  const UsuarioModel({
    required super.uid,
    required super.email,
    super.displayName,
    super.telefono,
    required super.role,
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

  factory UsuarioModel.fromEntity(Usuario entity) {
    if (entity is Conductor) {
      return UsuarioModel(
        uid: entity.uid,
        email: entity.email,
        displayName: entity.displayName,
        telefono: entity.telefono,
        role: entity.role,
        createdAt: entity.createdAt,
        tipoDocumento: entity.tipoDocumento,
        numeroDocumento: entity.numeroDocumento,
        photoUrl: entity.photoUrl,
        isOnline: entity.isOnline,
        currentLat: entity.currentLat,
        currentLng: entity.currentLng,
        vehicleModel: entity.vehicleModel,
        vehiclePlate: entity.vehiclePlate,
        vehicleColor: entity.vehicleColor ?? AppConstants.officialTaxiColor,
        empresaTaxi: entity.empresaTaxi,
        numeroMovil: entity.numeroMovil,
        rating: entity.rating,
        totalRides: entity.totalRides,
      );
    }
    if (entity is Pasajero) {
      return UsuarioModel(
        uid: entity.uid,
        email: entity.email,
        displayName: entity.displayName,
        telefono: entity.telefono,
        role: entity.role,
        createdAt: entity.createdAt,
        tipoDocumento: entity.tipoDocumento,
        numeroDocumento: entity.numeroDocumento,
        photoUrl: entity.photoUrl,
        rating: entity.rating,
        totalRides: entity.totalRides,
      );
    }
    return UsuarioModel(
      uid: entity.uid,
      email: entity.email,
      displayName: entity.displayName,
      telefono: entity.telefono,
      role: entity.role,
      createdAt: entity.createdAt,
      tipoDocumento: entity.tipoDocumento,
      numeroDocumento: entity.numeroDocumento,
      photoUrl: entity.photoUrl,
    );
  }

  factory UsuarioModel.fromMap(Map<String, dynamic> map, String id) {
    final vehicle = map['vehicleInfo'] as Map<String, dynamic>?;

    return UsuarioModel(
      uid: id,
      email: map['email'] as String? ?? '',
      displayName: map['displayName'] as String?,
      telefono: map['telefono'] as String?,
      role: UserRoleX.fromValue(map['rol'] as String? ?? map['role'] as String?),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
      tipoDocumento: map['tipoDocumento'] as String?,
      numeroDocumento: map['numeroDocumento'] as String?,
      photoUrl: map['photoUrl'] as String?,
      isOnline: map['isOnline'] as bool? ?? false,
      currentLat: (map['currentLat'] as num?)?.toDouble(),
      currentLng: (map['currentLng'] as num?)?.toDouble(),
      vehicleModel: vehicle?['model'] as String? ?? map['vehicleModel'] as String?,
      vehiclePlate: vehicle?['plate'] as String? ?? map['vehiclePlate'] as String?,
      vehicleColor: vehicle?['color'] as String? ?? map['vehicleColor'] as String? ?? AppConstants.officialTaxiColor,
      empresaTaxi: vehicle?['empresa'] as String? ?? map['empresaTaxi'] as String?,
      numeroMovil: vehicle?['movil'] as String? ?? map['numeroMovil'] as String?,
      rating: (map['rating'] as num?)?.toDouble() ?? 5.0,
      totalRides: (map['totalRides'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'telefono': telefono,
      'rol': role.toValue(),
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      if (tipoDocumento != null) 'tipoDocumento': tipoDocumento,
      if (numeroDocumento != null) 'numeroDocumento': numeroDocumento,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'isOnline': isOnline,
      if (currentLat != null) 'currentLat': currentLat,
      if (currentLng != null) 'currentLng': currentLng,
      if (role == UserRole.conductor) ...{
        'vehicleInfo': {
          'model': vehicleModel,
          'plate': vehiclePlate,
          'color': vehicleColor ?? AppConstants.officialTaxiColor,
          if (empresaTaxi != null) 'empresa': empresaTaxi,
          if (numeroMovil != null) 'movil': numeroMovil,
        },
      },
      'rating': rating,
      'totalRides': totalRides,
    };
  }

  Usuario toEntity() {
    if (role == UserRole.conductor) {
      return toConductor();
    }
    return toPasajero();
  }

  Conductor toConductor() => Conductor(
        uid: uid,
        email: email,
        displayName: displayName,
        telefono: telefono,
        role: role,
        createdAt: createdAt,
        tipoDocumento: tipoDocumento,
        numeroDocumento: numeroDocumento,
        photoUrl: photoUrl,
        isOnline: isOnline,
        currentLat: currentLat,
        currentLng: currentLng,
        vehicleModel: vehicleModel,
        vehiclePlate: vehiclePlate,
        vehicleColor: vehicleColor ?? AppConstants.officialTaxiColor,
        empresaTaxi: empresaTaxi,
        numeroMovil: numeroMovil,
        rating: rating,
        totalRides: totalRides,
      );

  Pasajero toPasajero() => Pasajero(
        uid: uid,
        email: email,
        displayName: displayName,
        telefono: telefono,
        role: role,
        createdAt: createdAt,
        tipoDocumento: tipoDocumento,
        numeroDocumento: numeroDocumento,
        photoUrl: photoUrl,
        rating: rating,
        totalRides: totalRides,
      );
}

