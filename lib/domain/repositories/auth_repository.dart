import 'package:drive_me_application_v02/core/utils/result.dart';
import 'package:drive_me_application_v02/domain/entities/usuario.dart';

abstract class AuthRepository {
  Stream<Usuario?> authStateChanges();
  Usuario? get currentUsuario;
  Future<Result<Usuario>> signInWithEmail({required String email, required String password});
  Future<Result<Usuario>> signUpWithEmail({
    required String email,
    required String password,
    required String nombre,
    required UserRole rol,
    String? telefono,
    String? tipoDocumento,
    String? numeroDocumento,
    String? vehicleModel,
    String? vehiclePlate,
    String? vehicleColor,
    String? empresaTaxi,
    String? numeroMovil,
  });
  Future<Result<void>> signOut();
  Future<Result<void>> reloadUser();
  bool get isEmailVerified;
  Future<Result<bool>> checkEmailVerified();
  Future<Result<void>> sendEmailVerification();
  Future<Result<void>> sendPasswordResetEmail(String email);
  Future<Result<Usuario>> signInWithGoogle(UserRole rol);
}

