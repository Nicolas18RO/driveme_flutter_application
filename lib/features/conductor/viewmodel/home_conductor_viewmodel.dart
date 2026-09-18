import 'dart:async';
import 'package:drive_me_application_v02/core/utils/view_state.dart';
import 'package:drive_me_application_v02/domain/entities/ubicacion.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:drive_me_application_v02/domain/repositories/usuario_repository.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';
import 'package:drive_me_application_v02/services/location_service.dart';
import 'package:drive_me_application_v02/services/realtime_service.dart';
import 'package:geolocator/geolocator.dart';

class HomeConductorViewModel extends BaseViewModel {
  final LocationService _locationService;
  final UsuarioRepository _usuarioRepository;
  final ViajeRepository _viajeRepository;
  final RealtimeService _realtimeService;

  String? _conductorId;
  bool _isOnline = false;
  Ubicacion? _currentLocation;
  Viaje? _incomingRequest;
  Viaje? _activeRide;

  StreamSubscription<Position>? _locationSubscription;
  StreamSubscription<List<Viaje>>? _requestsSubscription;
  StreamSubscription<List<Viaje>>? _activeRideSubscription;

  HomeConductorViewModel({
    required LocationService locationService,
    required UsuarioRepository usuarioRepository,
    required ViajeRepository viajeRepository,
    required RealtimeService realtimeService,
  })  : _locationService = locationService,
        _usuarioRepository = usuarioRepository,
        _viajeRepository = viajeRepository,
        _realtimeService = realtimeService;

  bool get isOnline => _isOnline;
  Ubicacion? get currentLocation => _currentLocation;
  Viaje? get incomingRequest => _incomingRequest;
  Viaje? get activeRide => _activeRide;
  bool get hasActiveRide => _activeRide != null && _activeRide!.isActive;

  Future<void> init(String conductorId) async {
    _conductorId = conductorId;
    setLoading();

    final locResult = await _locationService.getCurrentLocation();
    locResult.fold(
      (failure) => setError(failure.message),
      (loc) {
        _currentLocation = loc;
        setSuccess();
      },
    );

    // Escuchar si ya tiene un viaje activo asignado
    _activeRideSubscription = _viajeRepository.streamViajesDisponibles().listen((rides) {
      final myActive = rides.where((r) => r.driverId == conductorId && r.isActive).toList();
      _activeRide = myActive.isNotEmpty ? myActive.first : null;
      notifyListeners();
    });
  }

  Future<void> toggleOnline() async {
    if (_conductorId == null) return;

    final newStatus = !_isOnline;
    _isOnline = newStatus;
    notifyListeners();

    await _usuarioRepository.updateOnlineStatus(_conductorId!, newStatus);

    if (newStatus) {
      _startSendingLocation();
      _startListeningRequests();
    } else {
      _stopSendingLocation();
      _stopListeningRequests();
    }
  }

  void _startSendingLocation() {
    _locationSubscription?.cancel();
    _locationSubscription = _locationService.streamLocation(distanceFilter: 10).listen((pos) async {
      _currentLocation = Ubicacion(
        latitude: pos.latitude,
        longitude: pos.longitude,
        address: '',
      );
      if (_conductorId != null) {
        await _usuarioRepository.updateLocation(
          uid: _conductorId!,
          latitude: pos.latitude,
          longitude: pos.longitude,
        );
      }
      notifyListeners();
    });
  }

  void _stopSendingLocation() {
    _locationSubscription?.cancel();
    _locationSubscription = null;
  }

  void _startListeningRequests() {
    if (_conductorId == null) return;
    _requestsSubscription?.cancel();
    _requestsSubscription = _realtimeService
        .watchPendingRidesForDriver(_conductorId!)
        .listen((rides) {
      if (rides.isNotEmpty && !hasActiveRide) {
        // Tomar la primera solicitud entrante pendiente
        final pending = rides.firstWhere(
          (r) => r.isRequested,
          orElse: () => rides.first,
        );
        if (pending.isRequested) {
          _incomingRequest = pending;
          notifyListeners();
        }
      } else {
        _incomingRequest = null;
        notifyListeners();
      }
    });
  }

  void _stopListeningRequests() {
    _requestsSubscription?.cancel();
    _requestsSubscription = null;
    _incomingRequest = null;
    notifyListeners();
  }

  Future<bool> aceptarSolicitud({
    required String driverEmail,
    String? driverName,
  }) async {
    if (_incomingRequest == null || _conductorId == null) return false;

    setLoading();
    final rideId = _incomingRequest!.id;
    final result = await _viajeRepository.aceptarViaje(
      viajeId: rideId,
      driverId: _conductorId!,
      driverEmail: driverEmail,
      driverName: driverName,
    );

    return result.fold(
      (failure) {
        setError(failure.message);
        return false;
      },
      (_) {
        _incomingRequest = null;
        setSuccess();
        return true;
      },
    );
  }

  void rechazarSolicitud() {
    _incomingRequest = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _stopSendingLocation();
    _stopListeningRequests();
    _activeRideSubscription?.cancel();
    super.dispose();
  }
}
