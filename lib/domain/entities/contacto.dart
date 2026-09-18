class Contacto {
  final String id;
  final String nombre;
  final String telefono;
  final String parentesco;
  final DateTime fechaRegistro;

  const Contacto({
    required this.id,
    required this.nombre,
    required this.telefono,
    this.parentesco = 'Familiar',
    required this.fechaRegistro,
  });

  Contacto copyWith({
    String? id,
    String? nombre,
    String? telefono,
    String? parentesco,
    DateTime? fechaRegistro,
  }) {
    return Contacto(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      telefono: telefono ?? this.telefono,
      parentesco: parentesco ?? this.parentesco,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    );
  }
}
