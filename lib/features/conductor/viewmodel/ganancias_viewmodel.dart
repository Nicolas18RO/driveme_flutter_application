import 'package:drive_me_application_v02/core/utils/view_state.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';

class GananciasViewModel extends BaseViewModel {
  final ViajeRepository _viajeRepository;

  List<Viaje> _completedRides = [];
  double _totalGanancias = 0.0;
  int _totalViajes = 0;

  GananciasViewModel({
    required ViajeRepository viajeRepository,
  }) : _viajeRepository = viajeRepository;

  List<Viaje> get completedRides => _completedRides;
  double get totalGanancias => _totalGanancias;
  int get totalViajes => _totalViajes;
  double get promedioPorViaje =>
      _totalViajes > 0 ? (_totalGanancias / _totalViajes) : 0.0;

  Future<void> loadGanancias(String driverId) async {
    setLoading();
    final result = await _viajeRepository.getHistorialConductor(driverId);
    result.fold(
      (failure) => setError(failure.message),
      (rides) {
        _completedRides = rides.where((r) => r.isCompleted).toList();
        _totalViajes = _completedRides.length;
        _totalGanancias = _completedRides.fold(
          0.0,
          (sum, r) => sum + r.tarifa.precioTotal,
        );
        setSuccess();
      },
    );
  }
}
