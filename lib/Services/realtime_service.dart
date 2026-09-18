import 'package:drive_me_application_v02/domain/entities/usuario.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:drive_me_application_v02/domain/repositories/usuario_repository.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';

class RealtimeService {
  final ViajeRepository _viajeRepository;
  final UsuarioRepository _usuarioRepository;

  RealtimeService({
    required ViajeRepository viajeRepository,
    required UsuarioRepository usuarioRepository,
  })  : _viajeRepository = viajeRepository,
        _usuarioRepository = usuarioRepository;

  /// Stream reactivo de los cambios en el documento del viaje
  Stream<Viaje?> watchRide(String rideId) {
    return _viajeRepository.streamViaje(rideId);
  }

  /// Stream reactivo de la posición y datos del conductor asignado
  Stream<Usuario?> watchDriverLocation(String driverId) {
    return _usuarioRepository.streamUsuario(driverId);
  }

  /// Stream reactivo de solicitudes disponibles para el conductor
  Stream<List<Viaje>> watchPendingRidesForDriver(String driverId) {
    return _viajeRepository.streamSolicitudesParaConductor(driverId);
  }
}
