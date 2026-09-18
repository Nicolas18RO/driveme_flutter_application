import 'package:drive_me_application_v02/domain/entities/contacto.dart';

class ContactoModel extends Contacto {
  const ContactoModel({
    required super.id,
    required super.nombre,
    required super.telefono,
    super.parentesco,
    required super.fechaRegistro,
  });

  factory ContactoModel.fromEntity(Contacto c) {
    return ContactoModel(
      id: c.id,
      nombre: c.nombre,
      telefono: c.telefono,
      parentesco: c.parentesco,
      fechaRegistro: c.fechaRegistro,
    );
  }

  factory ContactoModel.fromMap(Map<String, dynamic> map, String id) {
    return ContactoModel(
      id: id,
      nombre: map['nombre'] as String? ?? '',
      telefono: map['telefono'] as String? ?? '',
      parentesco: map['parentesco'] as String? ?? 'Familiar',
      fechaRegistro: map['fechaRegistro'] != null
          ? DateTime.tryParse(map['fechaRegistro'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'telefono': telefono,
      'parentesco': parentesco,
      'fechaRegistro': fechaRegistro.toIso8601String(),
    };
  }
}
