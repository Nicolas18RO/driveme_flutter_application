import 'package:drive_me_application_v02/core/utils/result.dart';
import 'package:drive_me_application_v02/domain/entities/calificacion.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';

abstract class ViajeRepository {
  Future<Result<String>> crearViaje(Viaje viaje);
  Stream<Viaje?> streamViaje(String viajeId);
  Stream<List<Viaje>> streamViajesDisponibles();
  Stream<List<Viaje>> streamSolicitudesParaConductor(String conductorId);
  Future<Result<void>> aceptarViaje({
    required String viajeId,
    required String driverId,
    required String driverEmail,
    String? driverName,
  });
  Future<Result<void>> actualizarEstadoViaje({
    required String viajeId,
    required RideStatus status,
  });
  Future<Result<void>> notificarConductor({
    required String viajeId,
    required String conductorId,
  });
  Future<Result<void>> cancelarViaje(String viajeId);
  Future<Result<List<Viaje>>> getHistorialPasajero(String passengerId);
  Future<Result<List<Viaje>>> getHistorialConductor(String driverId);
  Future<Result<void>> calificarViaje(Calificacion calificacion);
  Future<Result<void>> simularAceptacionConductorDemo(String viajeId);
}
