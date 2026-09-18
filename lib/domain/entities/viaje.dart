import 'package:drive_me_application_v02/domain/entities/calificacion.dart';
import 'package:drive_me_application_v02/domain/entities/tarifa.dart';
import 'package:drive_me_application_v02/domain/entities/ubicacion.dart';

enum RideStatus {
  requested('requested', 'Buscando conductor...'),
  accepted('accepted', 'Conductor asignado'),
  onTheWay('on_the_way', 'Conductor en camino'),
  inProgress('in_progress', 'Viaje en curso'),
  completed('completed', 'Viaje completado'),
  cancelled('cancelled', 'Viaje cancelado');

  final String value;
  final String labelSpanish;

  const RideStatus(this.value, this.labelSpanish);

  String toValue() => value;

  static RideStatus fromValue(String? value) {
    switch (value) {
      case 'accepted':
        return RideStatus.accepted;
      case 'on_the_way':
        return RideStatus.onTheWay;
      case 'in_progress':
        return RideStatus.inProgress;
      case 'completed':
        return RideStatus.completed;
      case 'cancelled':
        return RideStatus.cancelled;
      case 'requested':
      default:
        return RideStatus.requested;
    }
  }
}

class Viaje {
  final String id;
  final String passengerId;
  final String passengerEmail;
  final String? passengerName;
  final String? driverId;
  final String? driverEmail;
  final String? driverName;
  final Ubicacion origen;
  final Ubicacion destino;
  final Tarifa tarifa;
  final RideStatus status;
  final List<Ubicacion> routePoints;
  final String? currentNotifiedDriverId;
  final List<String> candidateDriverIds;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Calificacion? calificacion;
  final String? codigoVerificacion;

  const Viaje({
    required this.id,
    required this.passengerId,
    required this.passengerEmail,
    this.passengerName,
    this.driverId,
    this.driverEmail,
    this.driverName,
    required this.origen,
    required this.destino,
    required this.tarifa,
    this.status = RideStatus.requested,
    this.routePoints = const [],
    this.currentNotifiedDriverId,
    this.candidateDriverIds = const [],
    required this.createdAt,
    this.updatedAt,
    this.calificacion,
    this.codigoVerificacion,
  });

  bool get isRequested => status == RideStatus.requested;
  bool get isAccepted => status == RideStatus.accepted;
  bool get isOnTheWay => status == RideStatus.onTheWay;
  bool get isInProgress => status == RideStatus.inProgress;
  bool get isCompleted => status == RideStatus.completed;
  bool get isCancelled => status == RideStatus.cancelled;
  bool get isActive => isRequested || isAccepted || isOnTheWay || isInProgress;

  Viaje copyWith({
    String? id,
    String? passengerId,
    String? passengerEmail,
    String? passengerName,
    String? driverId,
    String? driverEmail,
    String? driverName,
    Ubicacion? origen,
    Ubicacion? destino,
    Tarifa? tarifa,
    RideStatus? status,
    List<Ubicacion>? routePoints,
    String? currentNotifiedDriverId,
    List<String>? candidateDriverIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    Calificacion? calificacion,
    String? codigoVerificacion,
  }) {
    return Viaje(
      id: id ?? this.id,
      passengerId: passengerId ?? this.passengerId,
      passengerEmail: passengerEmail ?? this.passengerEmail,
      passengerName: passengerName ?? this.passengerName,
      driverId: driverId ?? this.driverId,
      driverEmail: driverEmail ?? this.driverEmail,
      driverName: driverName ?? this.driverName,
      origen: origen ?? this.origen,
      destino: destino ?? this.destino,
      tarifa: tarifa ?? this.tarifa,
      status: status ?? this.status,
      routePoints: routePoints ?? this.routePoints,
      currentNotifiedDriverId: currentNotifiedDriverId ?? this.currentNotifiedDriverId,
      candidateDriverIds: candidateDriverIds ?? this.candidateDriverIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      calificacion: calificacion ?? this.calificacion,
      codigoVerificacion: codigoVerificacion ?? this.codigoVerificacion,
    );
  }
}

