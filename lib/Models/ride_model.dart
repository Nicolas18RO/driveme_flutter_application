import 'package:latlong2/latlong.dart';

enum RideStatus {
  requested,
  accepted,
  inProgress,
  completed,
  cancelled,
}

extension RideStatusExtension on RideStatus {
  String toValue() {
    switch (this) {
      case RideStatus.requested:
        return 'requested';
      case RideStatus.accepted:
        return 'accepted';
      case RideStatus.inProgress:
        return 'in_progress';
      case RideStatus.completed:
        return 'completed';
      case RideStatus.cancelled:
        return 'cancelled';
    }
  }

  static RideStatus fromValue(String? value) {
    switch (value) {
      case 'accepted':
        return RideStatus.accepted;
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

  String get labelSpanish {
    switch (this) {
      case RideStatus.requested:
        return 'Buscando conductor...';
      case RideStatus.accepted:
        return 'Conductor en camino';
      case RideStatus.inProgress:
        return 'Viaje en curso';
      case RideStatus.completed:
        return 'Viaje finalizado';
      case RideStatus.cancelled:
        return 'Viaje cancelado';
    }
  }
}

class RideModel {
  final String id;
  final String passengerId;
  final String passengerEmail;
  final String? driverId;
  final String? driverEmail;
  final double originLat;
  final double originLng;
  final String originAddress;
  final double destLat;
  final double destLng;
  final String destAddress;
  final double distanceKm;
  final int durationMinutes;
  final double price;
  final RideStatus status;
  final List<LatLng> routePoints;
  final DateTime createdAt;

  RideModel({
    required this.id,
    required this.passengerId,
    required this.passengerEmail,
    this.driverId,
    this.driverEmail,
    required this.originLat,
    required this.originLng,
    this.originAddress = 'Origen',
    required this.destLat,
    required this.destLng,
    this.destAddress = 'Destino',
    required this.distanceKm,
    required this.durationMinutes,
    required this.price,
    this.status = RideStatus.requested,
    this.routePoints = const [],
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  LatLng get origin => LatLng(originLat, originLng);
  LatLng get destination => LatLng(destLat, destLng);

  Map<String, dynamic> toMap() {
    return {
      'passengerId': passengerId,
      'passengerEmail': passengerEmail,
      'driverId': driverId,
      'driverEmail': driverEmail,
      'originLat': originLat,
      'originLng': originLng,
      'originAddress': originAddress,
      'destLat': destLat,
      'destLng': destLng,
      'destAddress': destAddress,
      'distanceKm': distanceKm,
      'durationMinutes': durationMinutes,
      'price': price,
      'status': status.toValue(),
      'routePoints': routePoints
          .map((p) => {'lat': p.latitude, 'lng': p.longitude})
          .toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory RideModel.fromMap(Map<String, dynamic> map, String id) {
    List<LatLng> points = [];
    if (map['routePoints'] is List) {
      for (final item in (map['routePoints'] as List)) {
        if (item is Map) {
          final lat = (item['lat'] as num?)?.toDouble();
          final lng = (item['lng'] as num?)?.toDouble();
          if (lat != null && lng != null) {
            points.add(LatLng(lat, lng));
          }
        }
      }
    }

    return RideModel(
      id: id,
      passengerId: map['passengerId'] as String? ?? '',
      passengerEmail: map['passengerEmail'] as String? ?? '',
      driverId: map['driverId'] as String?,
      driverEmail: map['driverEmail'] as String?,
      originLat: (map['originLat'] as num?)?.toDouble() ?? 0.0,
      originLng: (map['originLng'] as num?)?.toDouble() ?? 0.0,
      originAddress: map['originAddress'] as String? ?? 'Origen',
      destLat: (map['destLat'] as num?)?.toDouble() ?? 0.0,
      destLng: (map['destLng'] as num?)?.toDouble() ?? 0.0,
      destAddress: map['destAddress'] as String? ?? 'Destino',
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0.0,
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 0,
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      status: RideStatusExtension.fromValue(map['status'] as String?),
      routePoints: points,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  RideModel copyWith({
    String? id,
    String? passengerId,
    String? passengerEmail,
    String? driverId,
    String? driverEmail,
    double? originLat,
    double? originLng,
    String? originAddress,
    double? destLat,
    double? destLng,
    String? destAddress,
    double? distanceKm,
    int? durationMinutes,
    double? price,
    RideStatus? status,
    List<LatLng>? routePoints,
    DateTime? createdAt,
  }) {
    return RideModel(
      id: id ?? this.id,
      passengerId: passengerId ?? this.passengerId,
      passengerEmail: passengerEmail ?? this.passengerEmail,
      driverId: driverId ?? this.driverId,
      driverEmail: driverEmail ?? this.driverEmail,
      originLat: originLat ?? this.originLat,
      originLng: originLng ?? this.originLng,
      originAddress: originAddress ?? this.originAddress,
      destLat: destLat ?? this.destLat,
      destLng: destLng ?? this.destLng,
      destAddress: destAddress ?? this.destAddress,
      distanceKm: distanceKm ?? this.distanceKm,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      price: price ?? this.price,
      status: status ?? this.status,
      routePoints: routePoints ?? this.routePoints,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
