import 'package:drive_me_application_v02/core/errors/failures.dart';
import 'package:drive_me_application_v02/core/utils/result.dart';
import 'package:drive_me_application_v02/data/datasources/firestore_datasource.dart';
import 'package:drive_me_application_v02/data/models/contacto_model.dart';
import 'package:drive_me_application_v02/data/models/usuario_model.dart';
import 'package:drive_me_application_v02/domain/entities/conductor.dart';
import 'package:drive_me_application_v02/domain/entities/contacto.dart';
import 'package:drive_me_application_v02/domain/entities/usuario.dart';
import 'package:drive_me_application_v02/domain/repositories/usuario_repository.dart';

class UsuarioRepositoryImpl implements UsuarioRepository {

  final FirestoreDataSource _firestoreDataSource;

  UsuarioRepositoryImpl({
    required FirestoreDataSource firestoreDataSource,
  }) : _firestoreDataSource = firestoreDataSource;

  @override
  Future<Result<Usuario>> getUsuario(String uid) async {
    try {
      final model = await _firestoreDataSource.getUser(uid);
      if (model == null) {
        return Result.failure(const NotFoundFailure('Usuario no encontrado'));
      }
      return Result.success(model.toEntity());
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> saveUsuario(Usuario usuario) async {
    try {
      final model = UsuarioModel.fromEntity(usuario);
      await _firestoreDataSource.saveUser(model);
      return Result.success(null);
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> updateRol(String uid, UserRole rol) async {
    try {
      final current = await _firestoreDataSource.getUser(uid);
      if (current != null) {
        final updated = UsuarioModel(
          uid: current.uid,
          email: current.email,
          displayName: current.displayName,
          telefono: current.telefono,
          role: rol,
          createdAt: current.createdAt,
          isOnline: current.isOnline,
          currentLat: current.currentLat,
          currentLng: current.currentLng,
          vehicleModel: current.vehicleModel,
          vehiclePlate: current.vehiclePlate,
          vehicleColor: current.vehicleColor,
          rating: current.rating,
          totalRides: current.totalRides,
        );
        await _firestoreDataSource.saveUser(updated);
      }
      return Result.success(null);
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> updateOnlineStatus(String uid, bool isOnline) async {
    try {
      await _firestoreDataSource.updateUserOnlineStatus(uid, isOnline);
      return Result.success(null);
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> updateLocation({
    required String uid,
    required double latitude,
    required double longitude,
  }) async {
    try {
      await _firestoreDataSource.updateUserLocation(uid, latitude, longitude);
      return Result.success(null);
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<Conductor>>> getConductoresDisponibles() async {
    try {
      final list = await _firestoreDataSource.getOnlineDrivers();
      final conductores = list.map((m) => m.toConductor()).toList();
      return Result.success(conductores);
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<Usuario?> streamUsuario(String uid) {
    return _firestoreDataSource.streamUser(uid).map((model) => model?.toEntity());
  }

  @override
  Future<Result<List<Contacto>>> getContactos(String userId) async {
    try {
      final list = await _firestoreDataSource.getContactos(userId);
      return Result.success(list);
    } catch (e) {
      return Result.failure(ServerFailure('Error al obtener contactos: $e'));
    }
  }

  @override
  Future<Result<Contacto>> addContacto(String userId, Contacto contacto) async {
    try {
      final model = ContactoModel.fromEntity(contacto);
      final id = await _firestoreDataSource.addContacto(userId, model);
      return Result.success(contacto.copyWith(id: id));
    } catch (e) {
      return Result.failure(ServerFailure('Error al guardar contacto: $e'));
    }
  }

  @override
  Future<Result<void>> deleteContacto(String userId, String contactoId) async {
    try {
      await _firestoreDataSource.deleteContacto(userId, contactoId);
      return Result.success(null);
    } catch (e) {
      return Result.failure(ServerFailure('Error al eliminar contacto: $e'));
    }
  }
}

