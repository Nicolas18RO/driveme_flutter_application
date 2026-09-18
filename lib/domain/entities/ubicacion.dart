class Ubicacion {
  final double latitude;
  final double longitude;
  final String address;
  final String? reference;

  const Ubicacion({
    required this.latitude,
    required this.longitude,
    required this.address,
    this.reference,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Ubicacion &&
          runtimeType == other.runtimeType &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => latitude.hashCode ^ longitude.hashCode;
}
