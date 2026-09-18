import 'dart:async';
import 'package:drive_me_application_v02/core/utils/view_state.dart';
import 'package:drive_me_application_v02/domain/entities/ubicacion.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:drive_me_application_v02/domain/repositories/usuario_repository.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';
import 'package:drive_me_application_v02/services/location_service.dart';
import 'package:drive_me_application_v02/services/realtime_service.dart';
import 'package:geolocator/geolocator.dart';

class ViajeActivoViewModel extends BaseViewModel {
  final String rideId;
  final String conductorId;
  final RealtimeService _realtimeService;
  final ViajeRepository _viajeRepository;
  final LocationService _locationService;
  final UsuarioRepository _usuarioRepository;

  Viaje? _viaje;
  Ubicacion? _currentLocation;
  StreamSubscription<Viaje?>? _rideSubscription;
  StreamSubscription<Position>? _locationSubscription;

  ViajeActivoViewModel({
    required this.rideId,
    required this.conductorId,
    required RealtimeService realtimeService,
    required ViajeRepository viajeRepository,
    required LocationService locationService,
    required UsuarioRepository usuarioRepository,
  })  : _realtimeService = realtimeService,
        _viajeRepository = viajeRepository,
        _locationService = locationService,
        _usuarioRepository = usuarioRepository {
    _startListening();
    _startSendingLocation();
  }

  Viaje? get viaje => _viaje;
  Ubicacion? get currentLocation => _currentLocation;
  bool get isCompleted => _viaje?.isCompleted ?? false;
  bool get isCancelled => _viaje?.isCancelled ?? false;

  void _startListening() {
    setLoading();
    _rideSubscription = _realtimeService.watchRide(rideId).listen((v) {
      _viaje = v;
      if (v != null) {
        setSuccess();
      } else {
        setError('El viaje no existe');
      }
      notifyListeners();
    }, onError: (e) {
      setError('Error en stream de viaje: $e');
    });
  }

  void _startSendingLocation() {
    _locationSubscription = _locationService.streamLocation(distanceFilter: 10).listen((pos) async {
      _currentLocation = Ubicacion(
        latitude: pos.latitude,
        longitude: pos.longitude,
        address: '',
      );
      await _usuarioRepository.updateLocation(
        uid: conductorId,
        latitude: pos.latitude,
        longitude: pos.longitude,
      );
      notifyListeners();
    });
  }

  Future<bool> avanzarEstado() async {
    if (_viaje == null) return false;

    setLoading();
    RideStatus nextStatus;
    if (_viaje!.isAccepted) {
      nextStatus = RideStatus.onTheWay;
    } else if (_viaje!.isOnTheWay) {
      nextStatus = RideStatus.inProgress;
    } else if (_viaje!.isInProgress) {
      nextStatus = RideStatus.completed;
    } else {
      setIdle();
      return true;
    }

    final result = await _viajeRepository.actualizarEstadoViaje(
      viajeId: rideId,
      status: nextStatus,
    );

    return result.fold(
      (failure) {
        setError(failure.message);
        return false;
      },
      (_) {
        setSuccess();
        return true;
      },
    );
  }

  Future<bool> cancelarViaje() async {
    setLoading();
    final result = await _viajeRepository.cancelarViaje(rideId);
    return result.fold(
      (failure) {
        setError(failure.message);
        return false;
      },
      (_) {
        setSuccess();
        return true;
      },
    );
  }

  @override
  void dispose() {
    _rideSubscription?.cancel();
    _locationSubscription?.cancel();
    super.dispose();
  }
}
