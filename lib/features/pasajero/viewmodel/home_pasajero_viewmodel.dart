import 'dart:async';
import 'package:drive_me_application_v02/core/utils/view_state.dart';
import 'package:drive_me_application_v02/domain/entities/ubicacion.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';
import 'package:drive_me_application_v02/services/location_service.dart';
import 'package:geolocator/geolocator.dart';

class HomePasajeroViewModel extends BaseViewModel {
  final LocationService _locationService;
  final ViajeRepository _viajeRepository;

  Ubicacion? _currentLocation;
  Viaje? _activeRide;
  StreamSubscription<Position>? _locationSubscription;
  StreamSubscription<List<Viaje>>? _activeRideSubscription;

  HomePasajeroViewModel({
    required LocationService locationService,
    required ViajeRepository viajeRepository,
  })  : _locationService = locationService,
        _viajeRepository = viajeRepository;

  Ubicacion? get currentLocation => _currentLocation;
  Viaje? get activeRide => _activeRide;
  bool get hasActiveRide => _activeRide != null && _activeRide!.isActive;

  Future<void> init(String passengerId) async {
    setLoading();
    final locResult = await _locationService.getCurrentLocation();
    locResult.fold(
      (failure) => setError(failure.message),
      (ubicacion) {
        _currentLocation = ubicacion;
        setSuccess();
      },
    );

    // Escuchar ubicación en tiempo real
    _locationSubscription = _locationService.streamLocation(distanceFilter: 15).listen(
      (pos) async {
        final address = await _locationService.getAddressFromCoordinates(pos.latitude, pos.longitude);
        _currentLocation = Ubicacion(
          latitude: pos.latitude,
          longitude: pos.longitude,
          address: address,
        );
        notifyListeners();
      },
    );

    // Escuchar si el pasajero tiene algún viaje activo
    _activeRideSubscription = _viajeRepository.streamViajesDisponibles().listen((rides) {
      final myRides = rides.where((r) => r.passengerId == passengerId && r.isActive).toList();
      _activeRide = myRides.isNotEmpty ? myRides.first : null;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    _activeRideSubscription?.cancel();
    super.dispose();
  }
}
