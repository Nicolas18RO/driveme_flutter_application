import 'package:drive_me_application_v02/core/utils/view_state.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';

class HistorialViewModel extends BaseViewModel {
  final ViajeRepository _viajeRepository;

  List<Viaje> _viajes = [];

  HistorialViewModel({
    required ViajeRepository viajeRepository,
  }) : _viajeRepository = viajeRepository;

  List<Viaje> get viajes => _viajes;

  Future<void> loadHistorialPasajero(String passengerId) async {
    setLoading();
    final result = await _viajeRepository.getHistorialPasajero(passengerId);
    result.fold(
      (failure) => setError(failure.message),
      (list) {
        _viajes = list;
        setSuccess();
      },
    );
  }

  Future<void> loadHistorialConductor(String driverId) async {
    setLoading();
    final result = await _viajeRepository.getHistorialConductor(driverId);
    result.fold(
      (failure) => setError(failure.message),
      (list) {
        _viajes = list;
        setSuccess();
      },
    );
  }
}
