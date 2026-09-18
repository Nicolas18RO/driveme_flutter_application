import 'dart:async';
import 'package:drive_me_application_v02/core/constants/app_constants.dart';
import 'package:drive_me_application_v02/core/utils/view_state.dart';
import 'package:drive_me_application_v02/domain/entities/calificacion.dart';
import 'package:drive_me_application_v02/domain/entities/conductor.dart';
import 'package:drive_me_application_v02/domain/entities/usuario.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';
import 'package:drive_me_application_v02/services/realtime_service.dart';

class ViajeEnCursoViewModel extends BaseViewModel {
  final String rideId;
  final RealtimeService _realtimeService;
  final ViajeRepository _viajeRepository;

  Viaje? _viaje;
  Usuario? _driver;
  StreamSubscription<Viaje?>? _rideSubscription;
  StreamSubscription<Usuario?>? _driverSubscription;

  ViajeEnCursoViewModel({
    required this.rideId,
    required RealtimeService realtimeService,
    required ViajeRepository viajeRepository,
  })  : _realtimeService = realtimeService,
        _viajeRepository = viajeRepository {
    _startListening();
  }

  Viaje? get viaje => _viaje;

  Usuario? get driver {
    if (_driver != null) return _driver;
    if (_viaje?.driverId == 'conductor_demo_ubate') {
      return const Conductor(
        uid: 'conductor_demo_ubate',
        email: 'carlos.taxi@driveme.com',
        displayName: 'Don Carlos Rodríguez',
        telefono: '3105559876',
        vehicleModel: 'Chevrolet Spark GT',
        vehiclePlate: 'WDF-123',
        vehicleColor: AppConstants.officialTaxiColor,
        empresaTaxi: 'Cootransubaté',
        numeroMovil: '042',
        rating: 4.9,
        totalRides: 148,
        isOnline: true,
        currentLat: AppConstants.ubateCenterLat + 0.002,
        currentLng: AppConstants.ubateCenterLng + 0.002,
      );
    }
    return null;
  }

  Conductor? get conductorInfo => driver is Conductor ? driver as Conductor : null;
  bool get hasDriver => _viaje?.driverId != null;
  bool get isCompleted => _viaje?.isCompleted ?? false;
  bool get isCancelled => _viaje?.isCancelled ?? false;

  void _startListening() {
    setLoading();
    _rideSubscription = _realtimeService.watchRide(rideId).listen((v) {
      _viaje = v;
      if (v != null) {
        setSuccess();
        // Si hay conductor asignado y no estamos escuchando su ubicación aún
        if (v.driverId != null && (_driverSubscription == null || _driver?.uid != v.driverId)) {
          _listenToDriver(v.driverId!);
        }
      } else {
        setError('El viaje solicitado no existe');
      }
      notifyListeners();
    }, onError: (e) {
      setError('Error en stream de viaje: $e');
    });
  }

  void _listenToDriver(String driverId) {
    _driverSubscription?.cancel();
    if (driverId == 'conductor_demo_ubate') {
      // Conductor demo en modo piloto 1 dispositivo: ya provisto en memoria
      return;
    }
    _driverSubscription = _realtimeService.watchDriverLocation(driverId).listen((d) {
      _driver = d;
      notifyListeners();
    });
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

  Future<bool> calificarViaje({
    required double estrellas,
    required String comentario,
  }) async {
    setLoading();
    final cal = Calificacion(
      viajeId: rideId,
      estrellas: estrellas,
      comentario: comentario,
      fecha: DateTime.now(),
    );

    final result = await _viajeRepository.calificarViaje(cal);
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
    _driverSubscription?.cancel();
    super.dispose();
  }
}
