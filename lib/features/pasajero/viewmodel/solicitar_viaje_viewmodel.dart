import 'dart:convert';
import 'dart:math';
import 'package:drive_me_application_v02/core/utils/view_state.dart';
import 'package:drive_me_application_v02/domain/entities/tarifa.dart';
import 'package:drive_me_application_v02/domain/entities/ubicacion.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';
import 'package:drive_me_application_v02/services/location_service.dart';
import 'package:drive_me_application_v02/services/matching_service.dart';
import 'package:drive_me_application_v02/services/tarifa_service.dart';
import 'package:http/http.dart' as http;

class SolicitarViajeViewModel extends BaseViewModel {
  final ViajeRepository _viajeRepository;
  final TarifaService _tarifaService;
  final MatchingService _matchingService;
  final LocationService _locationService;

  Ubicacion? _origin;
  Ubicacion? _destination;
  Tarifa? _estimatedTarifa;
  List<Ubicacion> _routePoints = [];
  String _selectedVehicleType = 'Estándar';
  String? _createdRideId;

  SolicitarViajeViewModel({
    required ViajeRepository viajeRepository,
    required TarifaService tarifaService,
    required MatchingService matchingService,
    required LocationService locationService,
  })  : _viajeRepository = viajeRepository,
        _tarifaService = tarifaService,
        _matchingService = matchingService,
        _locationService = locationService;

  Ubicacion? get origin => _origin;
  Ubicacion? get destination => _destination;
  Tarifa? get estimatedTarifa => _estimatedTarifa;
  List<Ubicacion> get routePoints => _routePoints;
  String get selectedVehicleType => _selectedVehicleType;
  String? get createdRideId => _createdRideId;
  bool get canRequest => _origin != null && _destination != null && _estimatedTarifa != null;

  void setVehicleType(String type) {
    _selectedVehicleType = type;
    if (_origin != null && _destination != null) {
      _recalculateTarifa();
    }
    notifyListeners();
  }

  Future<void> setOrigin(Ubicacion origin) async {
    _origin = origin;
    if (_destination != null) {
      await calculateRoute();
    } else {
      notifyListeners();
    }
  }

  Future<void> setDestination(Ubicacion destination) async {
    _destination = destination;
    if (_origin != null) {
      await calculateRoute();
    } else {
      notifyListeners();
    }
  }

  Future<void> onMapTapped(double lat, double lng) async {
    final address = await _locationService.getAddressFromCoordinates(lat, lng);
    await setDestination(Ubicacion(
      latitude: lat,
      longitude: lng,
      address: address,
    ));
  }

  Future<void> calculateRoute() async {
    if (_origin == null || _destination == null) return;

    setLoading();
    try {
      final originLon = _origin!.longitude;
      final originLat = _origin!.latitude;
      final destLon = _destination!.longitude;
      final destLat = _destination!.latitude;

      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '$originLon,$originLat;$destLon,$destLat'
        '?overview=full&geometries=geojson',
      );

      final response = await http.get(url).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['code'] == 'Ok' &&
            data['routes'] != null &&
            (data['routes'] as List).isNotEmpty) {
          final route = data['routes'][0];
          final double distanceMeters = (route['distance'] as num).toDouble();
          final double durationSeconds = (route['duration'] as num).toDouble();

          final double distanceKm = (distanceMeters / 1000.0 * 10).roundToDouble() / 10.0;
          final int durationMinutes = max(1, (durationSeconds / 60.0).ceil());

          final coords = route['geometry']['coordinates'] as List;
          _routePoints = coords.map((c) {
            final lon = (c[0] as num).toDouble();
            final lat = (c[1] as num).toDouble();
            return Ubicacion(latitude: lat, longitude: lon, address: '');
          }).toList();

          _calculateTarifa(distanceKm, durationMinutes);
          setSuccess();
          return;
        }
      }
    } catch (_) {
      // Fallback a cálculo Haversine si OSRM no responde
    }

    // Fallback con distancia directa
    final distanceKm = LocationService.calculateDistanceKm(
      _origin!.latitude,
      _origin!.longitude,
      _destination!.latitude,
      _destination!.longitude,
    );
    final durationMinutes = max(2, (distanceKm * 2.5).ceil());
    _routePoints = [_origin!, _destination!];
    _calculateTarifa(distanceKm, durationMinutes);
    setSuccess();
  }

  void _calculateTarifa(double distanceKm, int durationMinutes) {
    double surge = 1.0;
    if (_selectedVehicleType == 'Confort') surge = 1.3;
    if (_selectedVehicleType == 'Van') surge = 1.8;

    _estimatedTarifa = _tarifaService.calcularTarifa(
      distanciaKm: distanceKm,
      duracionMinutos: durationMinutes,
      surgeMultiplier: surge,
    );
    notifyListeners();
  }

  void _recalculateTarifa() {
    if (_estimatedTarifa != null) {
      _calculateTarifa(_estimatedTarifa!.distanciaKm, _estimatedTarifa!.duracionMinutos);
    }
  }

  Future<String?> requestRide({
    required String passengerId,
    required String passengerEmail,
    String? passengerName,
  }) async {
    if (!canRequest) {
      setError('Debes definir origen y destino válidos');
      return null;
    }

    setLoading();

    final pin = (1000 + Random().nextInt(9000)).toString();

    final viaje = Viaje(
      id: '',
      passengerId: passengerId,
      passengerEmail: passengerEmail,
      passengerName: passengerName,
      origen: _origin!,
      destino: _destination!,
      tarifa: _estimatedTarifa!,
      status: RideStatus.requested,
      routePoints: _routePoints,
      createdAt: DateTime.now(),
      codigoVerificacion: pin,
    );

    final result = await _viajeRepository.crearViaje(viaje);

    return result.fold(
      (failure) {
        setError(failure.message);
        return null;
      },
      (rideId) async {
        _createdRideId = rideId;
        // Iniciar matching automático
        await _matchingService.startMatching(
          rideId: rideId,
          originLat: _origin!.latitude,
          originLng: _origin!.longitude,
        );
        setSuccess();
        return rideId;
      },
    );
  }
}
