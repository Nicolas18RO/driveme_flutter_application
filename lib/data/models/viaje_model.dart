import 'package:drive_me_application_v02/data/models/calificacion_model.dart';
import 'package:drive_me_application_v02/data/models/tarifa_model.dart';
import 'package:drive_me_application_v02/data/models/ubicacion_model.dart';
import 'package:drive_me_application_v02/domain/entities/ubicacion.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';

class ViajeModel extends Viaje {
  const ViajeModel({
    required super.id,
    required super.passengerId,
    required super.passengerEmail,
    super.passengerName,
    super.driverId,
    super.driverEmail,
    super.driverName,
    required super.origen,
    required super.destino,
    required super.tarifa,
    super.status = RideStatus.requested,
    super.routePoints = const [],
    super.currentNotifiedDriverId,
    super.candidateDriverIds = const [],
    required super.createdAt,
    super.updatedAt,
    super.calificacion,
    super.codigoVerificacion,
  });

  factory ViajeModel.fromEntity(Viaje entity) {
    return ViajeModel(
      id: entity.id,
      passengerId: entity.passengerId,
      passengerEmail: entity.passengerEmail,
      passengerName: entity.passengerName,
      driverId: entity.driverId,
      driverEmail: entity.driverEmail,
      driverName: entity.driverName,
      origen: entity.origen,
      destino: entity.destino,
      tarifa: entity.tarifa,
      status: entity.status,
      routePoints: entity.routePoints,
      currentNotifiedDriverId: entity.currentNotifiedDriverId,
      candidateDriverIds: entity.candidateDriverIds,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      calificacion: entity.calificacion,
      codigoVerificacion: entity.codigoVerificacion,
    );
  }

  factory ViajeModel.fromMap(Map<String, dynamic> map, String id) {
    final origen = UbicacionModel.fromMap({
      'lat': map['originLat'],
      'lng': map['originLng'],
      'address': map['originAddress'],
    });

    final destino = UbicacionModel.fromMap({
      'lat': map['destLat'],
      'lng': map['destLng'],
      'address': map['destAddress'],
    });

    final tarifa = TarifaModel.fromMap({
      'precioTotal': map['price'],
      'distanciaKm': map['distanceKm'],
      'duracionMinutos': map['durationMinutes'],
      'tarifaBase': map['baseFare'] ?? 1.5,
    });

    final List<Ubicacion> points = [];
    if (map['routePoints'] is List) {
      for (final p in (map['routePoints'] as List)) {
        if (p is Map) {
          final lat = (p['lat'] as num?)?.toDouble();
          final lng = (p['lng'] as num?)?.toDouble();
          if (lat != null && lng != null) {
            points.add(Ubicacion(
              latitude: lat,
              longitude: lng,
              address: '',
            ));
          }
        }
      }
    }

    final candidateDrivers = <String>[];
    if (map['candidateDriverIds'] is List) {
      for (final item in (map['candidateDriverIds'] as List)) {
        if (item is String) candidateDrivers.add(item);
      }
    }

    CalificacionModel? calificacion;
    if (map['rating'] is Map) {
      calificacion = CalificacionModel.fromMap(
        map['rating'] as Map<String, dynamic>,
        viajeId: id,
      );
    }

    return ViajeModel(
      id: id,
      passengerId: map['passengerId'] as String? ?? '',
      passengerEmail: map['passengerEmail'] as String? ?? '',
      passengerName: map['passengerName'] as String?,
      driverId: map['driverId'] as String?,
      driverEmail: map['driverEmail'] as String?,
      driverName: map['driverName'] as String?,
      origen: origen,
      destino: destino,
      tarifa: tarifa,
      status: RideStatus.fromValue(map['status'] as String?),
      routePoints: points,
      currentNotifiedDriverId: map['currentNotifiedDriverId'] as String?,
      candidateDriverIds: candidateDrivers,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'].toString())
          : null,
      calificacion: calificacion,
      codigoVerificacion: map['codigoVerificacion'] as String? ?? map['verificationCode'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'passengerId': passengerId,
      'passengerEmail': passengerEmail,
      'passengerName': passengerName,
      'driverId': driverId,
      'driverEmail': driverEmail,
      'driverName': driverName,
      'originLat': origen.latitude,
      'originLng': origen.longitude,
      'originAddress': origen.address,
      'destLat': destino.latitude,
      'destLng': destino.longitude,
      'destAddress': destino.address,
      'distanceKm': tarifa.distanciaKm,
      'durationMinutes': tarifa.duracionMinutos,
      'price': tarifa.precioTotal,
      'baseFare': tarifa.tarifaBase,
      'status': status.toValue(),
      'routePoints': routePoints
          .map((p) => {'lat': p.latitude, 'lng': p.longitude})
          .toList(),
      if (currentNotifiedDriverId != null)
        'currentNotifiedDriverId': currentNotifiedDriverId,
      'candidateDriverIds': candidateDriverIds,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      if (calificacion != null)
        'rating': CalificacionModel.fromEntity(calificacion!).toMap(),
      if (codigoVerificacion != null)
        'codigoVerificacion': codigoVerificacion,
    };
  }

  Viaje toEntity() => Viaje(
        id: id,
        passengerId: passengerId,
        passengerEmail: passengerEmail,
        passengerName: passengerName,
        driverId: driverId,
        driverEmail: driverEmail,
        driverName: driverName,
        origen: origen,
        destino: destino,
        tarifa: tarifa,
        status: status,
        routePoints: routePoints,
        currentNotifiedDriverId: currentNotifiedDriverId,
        candidateDriverIds: candidateDriverIds,
        createdAt: createdAt,
        updatedAt: updatedAt,
        calificacion: calificacion,
        codigoVerificacion: codigoVerificacion,
      );
}
