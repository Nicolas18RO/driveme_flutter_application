import 'package:drive_me_application_v02/core/utils/result.dart';
import 'package:drive_me_application_v02/domain/entities/conductor.dart';
import 'package:drive_me_application_v02/domain/entities/contacto.dart';
import 'package:drive_me_application_v02/domain/entities/usuario.dart';

abstract class UsuarioRepository {
  Future<Result<Usuario>> getUsuario(String uid);
  Future<Result<void>> saveUsuario(Usuario usuario);
  Future<Result<void>> updateRol(String uid, UserRole rol);
  Future<Result<void>> updateOnlineStatus(String uid, bool isOnline);
  Future<Result<void>> updateLocation({
    required String uid,
    required double latitude,
    required double longitude,
  });
  Future<Result<List<Conductor>>> getConductoresDisponibles();
  Stream<Usuario?> streamUsuario(String uid);

  // Contactos de Confianza
  Future<Result<List<Contacto>>> getContactos(String userId);
  Future<Result<Contacto>> addContacto(String userId, Contacto contacto);
  Future<Result<void>> deleteContacto(String userId, String contactoId);
}

