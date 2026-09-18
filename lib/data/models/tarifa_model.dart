import 'package:drive_me_application_v02/domain/entities/tarifa.dart';

class TarifaModel extends Tarifa {
  const TarifaModel({
    required super.precioTotal,
    required super.distanciaKm,
    required super.duracionMinutos,
    required super.tarifaBase,
  });

  factory TarifaModel.fromEntity(Tarifa entity) {
    return TarifaModel(
      precioTotal: entity.precioTotal,
      distanciaKm: entity.distanciaKm,
      duracionMinutos: entity.duracionMinutos,
      tarifaBase: entity.tarifaBase,
    );
  }

  factory TarifaModel.fromMap(Map<String, dynamic> map) {
    return TarifaModel(
      precioTotal: (map['precioTotal'] as num?)?.toDouble() ?? 0.0,
      distanciaKm: (map['distanciaKm'] as num?)?.toDouble() ?? 0.0,
      duracionMinutos: (map['duracionMinutos'] as num?)?.toInt() ?? 0,
      tarifaBase: (map['tarifaBase'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'precioTotal': precioTotal,
      'distanciaKm': distanciaKm,
      'duracionMinutos': duracionMinutos,
      'tarifaBase': tarifaBase,
    };
  }

  Tarifa toEntity() => Tarifa(
        precioTotal: precioTotal,
        distanciaKm: distanciaKm,
        duracionMinutos: duracionMinutos,
        tarifaBase: tarifaBase,
      );
}
