class AppConstants {
  // Colecciones de Firestore
  static const String usersCollection = 'users';
  static const String ridesCollection = 'rides';

  // Roles de usuario
  static const String rolePasajero = 'pasajero';
  static const String roleConductor = 'conductor';

  // Estados del Viaje
  static const String statusRequested = 'requested';         // Buscando conductor
  static const String statusAccepted = 'accepted';           // Aceptado por conductor
  static const String statusOnTheWay = 'on_the_way';         // Conductor en camino a recoger
  static const String statusInProgress = 'in_progress';       // Pasajero a bordo, viaje en curso
  static const String statusCompleted = 'completed';         // Viaje completado
  static const String statusCancelled = 'cancelled';         // Viaje cancelado

  // Tarifas por defecto para el municipio de Ubaté (en COP)
  static const double baseFare = 3000.0;         // Tarifa base de arranque
  static const double perKmFare = 1200.0;        // Costo por kilómetro
  static const double perMinuteFare = 200.0;     // Costo por minuto
  static const double minimumFare = 6000.0;      // Carrera mínima urbana en Ubaté

  // Radio de cobertura para matching de conductores (en kilómetros)
  static const double matchingRadiusKm = 10.0;
  static const int requestTimeoutSeconds = 15;

  // Villa de San Diego de Ubaté - Coordenadas oficiales
  static const double ubateCenterLat = 5.3082;
  static const double ubateCenterLng = -73.8169;

  // Color oficial reglamentario de la flota de taxis públicos
  static const String officialTaxiColor = 'Amarillo Taxi Oficial';
}

class UbatePlace {
  final String name;
  final String address;
  final double lat;
  final double lng;
  final String category;

  const UbatePlace({
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.category,
  });

  double get latitude => lat;
  double get longitude => lng;
}

class UbateLocations {
  static const List<UbatePlace> keyPlaces = [
    UbatePlace(
      name: 'Parque Principal (Basílica del Santo Cristo)',
      address: 'Carrera 7 # 6-40, Centro, Ubaté',
      lat: 5.3082,
      lng: -73.8169,
      category: 'Parque / Centro',
    ),
    UbatePlace(
      name: 'Hospital El Salvador de Ubaté',
      address: 'Calle 9 # 3-50, Ubaté',
      lat: 5.3125,
      lng: -73.8198,
      category: 'Salud',
    ),
    UbatePlace(
      name: 'Terminal de Transportes de Ubaté',
      address: 'Carrera 2 # 9-10, Ubaté',
      lat: 5.3142,
      lng: -73.8135,
      category: 'Transporte',
    ),
    UbatePlace(
      name: 'Plaza de Mercado de Ubaté',
      address: 'Carrera 8 # 4-20, Ubaté',
      lat: 5.3060,
      lng: -73.8190,
      category: 'Comercio',
    ),
    UbatePlace(
      name: 'Universidad de Cundinamarca (Sede Ubaté)',
      address: 'Calle 6 # 1-30, Ubaté',
      lat: 5.3045,
      lng: -73.8115,
      category: 'Educación',
    ),
  ];
}
