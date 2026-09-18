import 'package:drive_me_application_v02/domain/entities/calificacion.dart';

class CalificacionModel extends Calificacion {
  const CalificacionModel({
    required super.viajeId,
    required super.estrellas,
    required super.comentario,
    required super.fecha,
  });

  factory CalificacionModel.fromEntity(Calificacion entity) {
    return CalificacionModel(
      viajeId: entity.viajeId,
      estrellas: entity.estrellas,
      comentario: entity.comentario,
      fecha: entity.fecha,
    );
  }

  factory CalificacionModel.fromMap(Map<String, dynamic> map, {String? viajeId}) {
    return CalificacionModel(
      viajeId: viajeId ?? map['viajeId'] as String? ?? '',
      estrellas: (map['estrellas'] as num?)?.toDouble() ?? 5.0,
      comentario: map['comentario'] as String? ?? '',
      fecha: map['fecha'] != null
          ? DateTime.tryParse(map['fecha'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'viajeId': viajeId,
      'estrellas': estrellas,
      'comentario': comentario,
      'fecha': fecha.toIso8601String(),
    };
  }

  Calificacion toEntity() => Calificacion(
        viajeId: viajeId,
        estrellas: estrellas,
        comentario: comentario,
        fecha: fecha,
      );
}
