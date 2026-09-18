import 'dart:async';
import 'package:drive_me_application_v02/core/constants/app_constants.dart';
import 'package:drive_me_application_v02/core/errors/failures.dart';
import 'package:drive_me_application_v02/core/utils/result.dart';
import 'package:drive_me_application_v02/data/datasources/firebase_auth_datasource.dart';
import 'package:drive_me_application_v02/data/datasources/firestore_datasource.dart';
import 'package:drive_me_application_v02/data/models/usuario_model.dart';
import 'package:drive_me_application_v02/domain/entities/usuario.dart';
import 'package:drive_me_application_v02/domain/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource _authDataSource;
  final FirestoreDataSource _firestoreDataSource;

  Usuario? _cachedUsuario;

  AuthRepositoryImpl({
    required FirebaseAuthDataSource authDataSource,
    required FirestoreDataSource firestoreDataSource,
  })  : _authDataSource = authDataSource,
        _firestoreDataSource = firestoreDataSource;

  @override
  Stream<Usuario?> authStateChanges() {
    return _authDataSource.authStateChanges.asyncMap((user) async {
      if (user == null) {
        _cachedUsuario = null;
        return null;
      }
      try {
        final usuarioModel = await _firestoreDataSource.getUser(user.uid);
        _cachedUsuario = usuarioModel?.toEntity();
        return _cachedUsuario;
      } catch (_) {
        return null;
      }
    });
  }

  @override
  Usuario? get currentUsuario => _cachedUsuario;

  @override
  Future<Result<Usuario>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _authDataSource.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        return Result.failure(const AuthFailure('No se pudo obtener el usuario autenticado'));
      }

      final usuarioModel = await _firestoreDataSource.getUser(user.uid);
      if (usuarioModel == null) {
        return Result.failure(const NotFoundFailure('El perfil del usuario no existe en la base de datos'));
      }

      final usuario = usuarioModel.toEntity();
      _cachedUsuario = usuario;
      return Result.success(usuario);
    } on FirebaseAuthException catch (e) {
      return Result.failure(AuthFailure(_mapFirebaseAuthErrorMessage(e), e.code));
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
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
  }) async {
    try {
      debugPrint('👉 [AUTH] Intentando registrar usuario con correo: $email');
      final credential = await _authDataSource
          .createUserWithEmailAndPassword(
            email: email,
            password: password,
          )
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () => throw TimeoutException(
                'Tiempo de espera agotado al conectar con Firebase Authentication. Verifica que tengas conexión a internet y el método de Correo habilitado.'),
          );

      final user = credential.user;
      if (user == null) {
        return Result.failure(
            const AuthFailure('Error al crear usuario en Firebase'));
      }

      debugPrint('✅ [AUTH] Usuario creado con UID: ${user.uid}. Actualizando nombre...');
      await user.updateDisplayName(nombre).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          debugPrint('⚠️ [AUTH] Timeout actualizando displayName, continuando...');
        },
      );

      final usuarioModel = UsuarioModel(
        uid: user.uid,
        email: email.trim(),
        displayName: nombre.trim(),
        telefono: telefono?.trim(),
        role: rol,
        createdAt: DateTime.now(),
        tipoDocumento: tipoDocumento?.trim(),
        numeroDocumento: numeroDocumento?.trim(),
        isOnline: false,
        vehicleModel: vehicleModel?.trim(),
        vehiclePlate: vehiclePlate?.trim(),
        vehicleColor: vehicleColor?.trim() ?? 'Amarillo Taxi Oficial',
        empresaTaxi: empresaTaxi?.trim(),
        numeroMovil: numeroMovil?.trim(),
      );

      debugPrint('✉️ [AUTH] Enviando correo de verificación a $email...');
      try {
        await user.sendEmailVerification();
        debugPrint('✅ [AUTH] Correo de verificación enviado con éxito.');
      } catch (e) {
        debugPrint('⚠️ [AUTH] No se pudo enviar correo de verificación de inmediato: $e');
      }

      debugPrint('👉 [FIRESTORE] Guardando perfil en Firestore (colección users)...');
      await _firestoreDataSource.saveUser(usuarioModel).timeout(
            const Duration(seconds: 15),
            onTimeout: () => throw TimeoutException(
                'Tiempo de espera agotado al guardar en Firestore. Verifica que Firestore Database esté creada y las reglas publicadas.'),
          );

      debugPrint('✅ [FIRESTORE] Perfil guardado con éxito.');
      final usuario = usuarioModel.toEntity();
      _cachedUsuario = usuario;
      return Result.success(usuario);
    } on TimeoutException catch (e) {
      debugPrint('❌ [TIMEOUT] ${e.message}');
      return Result.failure(ServerFailure(e.message ?? 'Tiempo de espera agotado con Firebase'));
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ [FIREBASE_AUTH_ERROR] Code: ${e.code}, Message: ${e.message}');
      return Result.failure(AuthFailure(_mapFirebaseAuthErrorMessage(e), e.code));
    } catch (e) {
      debugPrint('❌ [UNKNOWN_ERROR] $e');
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  bool get isEmailVerified => _authDataSource.isEmailVerified;

  @override
  Future<Result<bool>> checkEmailVerified() async {
    try {
      final user = await _authDataSource.reloadUser();
      final verified = user?.emailVerified ?? false;
      return Result.success(verified);
    } catch (e) {
      return Result.failure(ServerFailure('Error al verificar el estado del correo: $e'));
    }
  }

  @override
  Future<Result<void>> sendEmailVerification() async {
    try {
      await _authDataSource.sendEmailVerification();
      return Result.success(null);
    } catch (e) {
      return Result.failure(ServerFailure('Error al reenviar correo de verificación: $e'));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _authDataSource.signOut();
      _cachedUsuario = null;
      return Result.success(null);
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> reloadUser() async {
    try {
      final user = await _authDataSource.reloadUser();
      if (user != null) {
        final usuarioModel = await _firestoreDataSource.getUser(user.uid);
        _cachedUsuario = usuarioModel?.toEntity();
      }
      return Result.success(null);
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> sendPasswordResetEmail(String email) async {
    try {
      await _authDataSource.sendPasswordResetEmail(email);
      return Result.success(null);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return Result.failure(const AuthFailure('No se encontró ninguna cuenta registrada con este correo.'));
      } else if (e.code == 'invalid-email') {
        return Result.failure(const AuthFailure('El formato de correo electrónico no es válido.'));
      }
      return Result.failure(AuthFailure(_mapFirebaseAuthErrorMessage(e)));
    } catch (e) {
      return Result.failure(ServerFailure('Error al enviar correo de recuperación: $e'));
    }
  }

  @override
  Future<Result<Usuario>> signInWithGoogle(UserRole rol) async {
    try {
      final credential = await _authDataSource.signInWithGoogle();
      if (credential == null || credential.user == null) {
        return Result.failure(const AuthFailure('Inicio de sesión con Google cancelado'));
      }

      final user = credential.user!;
      final existingModel = await _firestoreDataSource.getUser(user.uid);

      if (existingModel != null) {
        final usuario = existingModel.toEntity();
        _cachedUsuario = usuario;
        return Result.success(usuario);
      }

      // Registro por primera vez con Google
      final usuarioModel = UsuarioModel(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName ?? 'Usuario DriveMe',
        telefono: user.phoneNumber,
        role: rol,
        createdAt: DateTime.now(),
        photoUrl: user.photoURL,
        isOnline: false,
        vehicleColor: rol == UserRole.conductor ? AppConstants.officialTaxiColor : null,
      );

      await _firestoreDataSource.saveUser(usuarioModel);
      final usuario = usuarioModel.toEntity();
      _cachedUsuario = usuario;
      return Result.success(usuario);
    } on FirebaseAuthException catch (e) {
      return Result.failure(AuthFailure(_mapFirebaseAuthErrorMessage(e)));
    } catch (e) {
      return Result.failure(ServerFailure('Error con Google Sign-In: $e'));
    }
  }

  String _mapFirebaseAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No existe una cuenta con este correo electrónico';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Contraseña o credenciales incorrectas';
      case 'email-already-in-use':
        return 'Ya existe una cuenta registrada con este correo';
      case 'weak-password':
        return 'La contraseña es demasiado débil (mínimo 6 caracteres)';
      case 'invalid-email':
        return 'El formato de correo no es válido';
      default:
        return e.message ?? 'Ocurrió un error inesperado al autenticar';
    }
  }
}

