import 'package:drive_me_application_v02/domain/entities/ubicacion.dart';

class UbicacionModel extends Ubicacion {
  const UbicacionModel({
    required super.latitude,
    required super.longitude,
    required super.address,
    super.reference,
  });

  factory UbicacionModel.fromEntity(Ubicacion entity) {
    return UbicacionModel(
      latitude: entity.latitude,
      longitude: entity.longitude,
      address: entity.address,
      reference: entity.reference,
    );
  }

  factory UbicacionModel.fromMap(Map<String, dynamic> map) {
    return UbicacionModel(
      latitude: (map['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['lng'] as num?)?.toDouble() ?? 0.0,
      address: map['address'] as String? ?? '',
      reference: map['reference'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'lat': latitude,
      'lng': longitude,
      'address': address,
      if (reference != null) 'reference': reference,
    };
  }

  Ubicacion toEntity() => Ubicacion(
        latitude: latitude,
        longitude: longitude,
        address: address,
        reference: reference,
      );
}
