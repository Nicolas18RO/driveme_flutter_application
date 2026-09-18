import 'package:drive_me_application_v02/Models/user_model.dart';
import 'package:drive_me_application_v02/Services/auth_service.dart';
import 'package:drive_me_application_v02/Services/user_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService;
  final UserService _userService;

  AuthViewModel({
    AuthService? authService,
    UserService? userService,
  })  : _authService = authService ?? AuthService(),
        _userService = userService ?? UserService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  UserModel? _currentUserModel;
  UserModel? get currentUserModel => _currentUserModel;

  User? get currentUser => _authService.currentUser;
  Stream<User?> get authStateChanges => _authService.authStateChanges;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Iniciar sesión
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    final cleanPassword = password.trim();

    if (cleanEmail.isEmpty || cleanPassword.isEmpty) {
      _setError('Por favor, ingresa el correo y la contraseña.');
      return false;
    }

    _setLoading(true);
    _setError(null);

    try {
      final credential = await _authService.signInWithEmailAndPassword(
        email: cleanEmail,
        password: cleanPassword,
      );

      final user = credential.user;
      if (user == null) {
        _setError('No se pudo autenticar al usuario.');
        _setLoading(false);
        return false;
      }

      await user.reload();
      final refreshedUser = _authService.currentUser;

      if (refreshedUser != null && !refreshedUser.emailVerified) {
        _setError('Debes verificar tu correo electrónico antes de iniciar sesión.');
        _setLoading(false);
        return false;
      }

      await fetchUserProfile(user.uid);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      _handleAuthException(e);
      return false;
    } catch (e) {
      _setLoading(false);
      _setError('Ocurrió un error inesperado: $e');
      return false;
    }
  }

  // Registrar un nuevo usuario
  Future<bool> register({
    required String email,
    required String password,
    required String confirmPassword,
    required UserRole role,
  }) async {
    final cleanEmail = email.trim();
    final cleanPassword = password.trim();
    final cleanConfirm = confirmPassword.trim();

    if (cleanEmail.isEmpty || cleanPassword.isEmpty) {
      _setError('Por favor completa todos los campos.');
      return false;
    }

    if (cleanPassword != cleanConfirm) {
      _setError('¡Las contraseñas no coinciden!');
      return false;
    }

    if (cleanPassword.length < 6) {
      _setError('La contraseña debe tener al menos 6 caracteres.');
      return false;
    }

    _setLoading(true);
    _setError(null);

    try {
      final credential = await _authService.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: cleanPassword,
      );

      final user = credential.user;
      if (user == null) {
        _setError('No se pudo registrar al usuario.');
        _setLoading(false);
        return false;
      }

      final userModel = UserModel(
        uid: user.uid,
        email: cleanEmail,
        role: role,
        createdAt: DateTime.now(),
      );

      // Guardar el rol en Firestore
      await _userService.saveUser(userModel);
      _currentUserModel = userModel;

      // Enviar verificación de correo
      if (!user.emailVerified) {
        await _authService.sendEmailVerification(user);
      }

      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      _handleAuthException(e);
      return false;
    } catch (e) {
      _setLoading(false);
      _setError('Error al registrar usuario: $e');
      return false;
    }
  }

  // Iniciar sesión con Google
  Future<bool> loginWithGoogle({UserRole defaultRole = UserRole.usuario}) async {
    _setLoading(true);
    _setError(null);

    try {
      final credential = await _authService.singInWithGoogle();
      if (credential == null || credential.user == null) {
        _setLoading(false);
        return false;
      }

      final user = credential.user!;
      UserModel? existingProfile = await _userService.getUser(user.uid);

      if (existingProfile == null) {
        // Si es la primera vez que inicia sesión con Google, guardamos su rol por defecto
        existingProfile = UserModel(
          uid: user.uid,
          email: user.email ?? '',
          displayName: user.displayName,
          role: defaultRole,
          createdAt: DateTime.now(),
        );
        await _userService.saveUser(existingProfile);
      }

      _currentUserModel = existingProfile;
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      _handleAuthException(e);
      return false;
    } catch (e) {
      _setLoading(false);
      _setError('Error con Google Sign-In: $e');
      return false;
    }
  }

  // Obtener perfil y rol del usuario
  Future<UserModel?> fetchUserProfile(String uid) async {
    try {
      UserModel? profile = await _userService.getUser(uid);
      if (profile == null) {
        // Si no existe aún en Firestore, asignamos rol por defecto (usuario)
        final user = _authService.currentUser;
        profile = UserModel(
          uid: uid,
          email: user?.email ?? '',
          role: UserRole.usuario,
          displayName: user?.displayName,
          createdAt: DateTime.now(),
        );
        await _userService.saveUser(profile);
      }
      _currentUserModel = profile;
      notifyListeners();
      return profile;
    } catch (e) {
      _setError('No se pudo obtener el perfil de usuario: $e');
      return null;
    }
  }

  // Reenviar correo de verificación
  Future<bool> resendVerificationEmail() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        await _authService.sendEmailVerification(user);
        return true;
      }
      return false;
    } catch (e) {
      _setError('No se pudo reenviar el correo: $e');
      return false;
    }
  }

  // Cerrar sesión
  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authService.signOut();
      _currentUserModel = null;
    } finally {
      _setLoading(false);
    }
  }

  void _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        _setError('El formato del correo electrónico no es válido.');
        break;
      case 'user-disabled':
        _setError('Esta cuenta ha sido inhabilitada.');
        break;
      case 'user-not-found':
        _setError('No se encontró ningún usuario con ese correo electrónico.');
        break;
      case 'wrong-password':
        _setError('Contraseña incorrecta.');
        break;
      case 'email-already-in-use':
        _setError('Ya existe una cuenta registrada con ese correo.');
        break;
      case 'weak-password':
        _setError('La contraseña es demasiado débil (mínimo 6 caracteres).');
        break;
      case 'network-request-failed':
        _setError('Error de conexión a internet. Revisa tu red.');
        break;
      default:
        _setError(e.message ?? 'Error de autenticación: ${e.code}');
    }
  }
}
