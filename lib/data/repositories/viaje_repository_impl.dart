import 'package:drive_me_application_v02/core/constants/app_constants.dart';
import 'package:drive_me_application_v02/core/errors/failures.dart';
import 'package:drive_me_application_v02/core/utils/result.dart';
import 'package:drive_me_application_v02/data/datasources/firestore_datasource.dart';
import 'package:drive_me_application_v02/data/models/calificacion_model.dart';
import 'package:drive_me_application_v02/data/models/viaje_model.dart';
import 'package:drive_me_application_v02/domain/entities/calificacion.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';

class ViajeRepositoryImpl implements ViajeRepository {
  final FirestoreDataSource _firestoreDataSource;

  ViajeRepositoryImpl({
    required FirestoreDataSource firestoreDataSource,
  }) : _firestoreDataSource = firestoreDataSource;

  @override
  Future<Result<String>> crearViaje(Viaje viaje) async {
    try {
      final model = ViajeModel.fromEntity(viaje);
      final id = await _firestoreDataSource.createRide(model);
      return Result.success(id);
    } catch (e) {
      return Result.failure(ServerFailure('No se pudo crear el viaje: $e'));
    }
  }

  @override
  Stream<Viaje?> streamViaje(String viajeId) {
    return _firestoreDataSource.streamRide(viajeId).map((model) => model?.toEntity());
  }

  @override
  Stream<List<Viaje>> streamViajesDisponibles() {
    return _firestoreDataSource.streamAvailableRides().map((list) {
      return list.map((m) => m.toEntity()).toList();
    });
  }

  @override
  Stream<List<Viaje>> streamSolicitudesParaConductor(String conductorId) {
    return _firestoreDataSource.streamAvailableRides().map((list) {
      return list
          .where((m) =>
              m.currentNotifiedDriverId == conductorId ||
              (m.currentNotifiedDriverId == null && m.status == RideStatus.requested))
          .map((m) => m.toEntity())
          .toList();
    });
  }

  @override
  Future<Result<void>> aceptarViaje({
    required String viajeId,
    required String driverId,
    required String driverEmail,
    String? driverName,
  }) async {
    try {
      await _firestoreDataSource.acceptRide(
        rideId: viajeId,
        driverId: driverId,
        driverEmail: driverEmail,
        driverName: driverName,
      );
      return Result.success(null);
    } catch (e) {
      return Result.failure(ServerFailure('No se pudo aceptar el viaje: $e'));
    }
  }

  @override
  Future<Result<void>> actualizarEstadoViaje({
    required String viajeId,
    required RideStatus status,
  }) async {
    try {
      await _firestoreDataSource.updateRideStatus(viajeId, status.toValue());
      return Result.success(null);
    } catch (e) {
      return Result.failure(ServerFailure('No se pudo actualizar el estado: $e'));
    }
  }

  @override
  Future<Result<void>> notificarConductor({
    required String viajeId,
    required String conductorId,
  }) async {
    try {
      await _firestoreDataSource.updateCurrentNotifiedDriver(viajeId, conductorId);
      return Result.success(null);
    } catch (e) {
      return Result.failure(ServerFailure('Error al notificar al conductor: $e'));
    }
  }

  @override
  Future<Result<void>> cancelarViaje(String viajeId) async {
    try {
      await _firestoreDataSource.updateRideStatus(viajeId, AppConstants.statusCancelled);
      return Result.success(null);
    } catch (e) {
      return Result.failure(ServerFailure('No se pudo cancelar el viaje: $e'));
    }
  }

  @override
  Future<Result<List<Viaje>>> getHistorialPasajero(String passengerId) async {
    try {
      final list = await _firestoreDataSource.getRidesByPassenger(passengerId);
      return Result.success(list.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Result.failure(ServerFailure('Error al obtener historial: $e'));
    }
  }

  @override
  Future<Result<List<Viaje>>> getHistorialConductor(String driverId) async {
    try {
      final list = await _firestoreDataSource.getRidesByDriver(driverId);
      return Result.success(list.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Result.failure(ServerFailure('Error al obtener historial: $e'));
    }
  }

  @override
  Future<Result<void>> calificarViaje(Calificacion calificacion) async {
    try {
      final model = CalificacionModel.fromEntity(calificacion);
      await _firestoreDataSource.rateRide(calificacion.viajeId, model.toMap());
      return Result.success(null);
    } catch (e) {
      return Result.failure(ServerFailure('No se pudo calificar el viaje: $e'));
    }
  }

  @override
  Future<Result<void>> simularAceptacionConductorDemo(String viajeId) async {
    try {
      await _firestoreDataSource.simularAceptacionConductorDemo(viajeId);
      return Result.success(null);
    } catch (e) {
      return Result.failure(ServerFailure('No se pudo simular la aceptación: $e'));
    }
  }
}
