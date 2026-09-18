import 'dart:async';
import 'package:drive_me_application_v02/core/utils/view_state.dart';
import 'package:drive_me_application_v02/domain/entities/conductor.dart';
import 'package:drive_me_application_v02/domain/entities/pasajero.dart';
import 'package:drive_me_application_v02/domain/entities/usuario.dart';
import 'package:drive_me_application_v02/domain/repositories/auth_repository.dart';
import 'package:drive_me_application_v02/domain/repositories/usuario_repository.dart';

class AuthViewModel extends BaseViewModel {
  final AuthRepository _authRepository;
  final UsuarioRepository _usuarioRepository;

  Usuario? _currentUsuario;
  UserRole _selectedRole = UserRole.pasajero;
  StreamSubscription<Usuario?>? _authSubscription;

  AuthViewModel({
    required AuthRepository authRepository,
    required UsuarioRepository usuarioRepository,
  })  : _authRepository = authRepository,
        _usuarioRepository = usuarioRepository {
    _initAuthListener();
  }

  Usuario? get currentUsuario => _currentUsuario ?? _authRepository.currentUsuario;
  UserRole get selectedRole => _selectedRole;
  bool get isAuthenticated => currentUsuario != null;
  bool get isEmailVerified => _authRepository.isEmailVerified;
  bool get isPasajero => currentUsuario?.role == UserRole.pasajero;
  bool get isConductor => currentUsuario?.role == UserRole.conductor;

  void setRole(UserRole role) {
    _selectedRole = role;
    notifyListeners();
  }

  Future<bool> reloadAndCheckEmailVerification() async {
    setLoading();
    final result = await _authRepository.checkEmailVerified();
    return result.fold(
      (failure) {
        setError(failure.message);
        return false;
      },
      (verified) {
        setSuccess();
        notifyListeners();
        return verified;
      },
    );
  }

  Future<bool> resendVerificationEmail() async {
    setLoading();
    final result = await _authRepository.sendEmailVerification();
    return result.fold(
      (failure) {
        setError(failure.message);
        return false;
      },
      (_) {
        setSuccess();
        return true;
      },
    );
  }

  void _initAuthListener() {
    _authSubscription = _authRepository.authStateChanges().listen((usuario) {
      _currentUsuario = usuario;
      if (usuario != null) {
        _selectedRole = usuario.role;
      }
      notifyListeners();
    });
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    setLoading();
    final result = await _authRepository.signInWithEmail(
      email: email,
      password: password,
    );

    return result.fold(
      (failure) {
        setError(failure.message);
        return false;
      },
      (usuario) {
        _currentUsuario = usuario;
        _selectedRole = usuario.role;
        setSuccess();
        return true;
      },
    );
  }

  Future<bool> register({
    required String email,
    required String password,
    required String nombre,
    String? telefono,
    String? tipoDocumento,
    String? numeroDocumento,
    String? vehicleModel,
    String? vehiclePlate,
    String? vehicleColor,
    String? empresaTaxi,
    String? numeroMovil,
  }) async {
    setLoading();
    final result = await _authRepository.signUpWithEmail(
      email: email,
      password: password,
      nombre: nombre,
      rol: _selectedRole,
      telefono: telefono,
      tipoDocumento: tipoDocumento,
      numeroDocumento: numeroDocumento,
      vehicleModel: vehicleModel,
      vehiclePlate: vehiclePlate,
      vehicleColor: vehicleColor,
      empresaTaxi: empresaTaxi,
      numeroMovil: numeroMovil,
    );

    return result.fold(
      (failure) {
        setError(failure.message);
        return false;
      },
      (usuario) {
        _currentUsuario = usuario;
        setSuccess();
        return true;
      },
    );
  }

  Future<bool> updateProfilePhoto(String photoUrl) async {
    if (_currentUsuario == null) return false;
    setLoading();
    final updated = _currentUsuario is Conductor
        ? (_currentUsuario as Conductor).copyWith(photoUrl: photoUrl)
        : _currentUsuario!.copyWith(photoUrl: photoUrl);
    final res = await _usuarioRepository.saveUsuario(updated);
    return res.fold(
      (failure) {
        setError(failure.message);
        return false;
      },
      (_) {
        _currentUsuario = updated;
        setSuccess();
        return true;
      },
    );
  }

  Future<void> logout() async {
    setLoading();
    final result = await _authRepository.signOut();
    result.fold(
      (failure) => setError(failure.message),
      (_) {
        _currentUsuario = null;
        setIdle();
      },
    );
  }

  Future<void> refreshUsuarioProfile() async {
    if (_currentUsuario != null) {
      final res = await _usuarioRepository.getUsuario(_currentUsuario!.uid);
      res.fold((_) {}, (u) {
        _currentUsuario = u;
        notifyListeners();
      });
    }
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    setLoading();
    final result = await _authRepository.sendPasswordResetEmail(email);
    return result.fold(
      (failure) {
        setError(failure.message);
        return false;
      },
      (_) {
        setSuccess();
        return true;
      },
    );
  }

  Future<bool> loginWithGoogle() async {
    setLoading();
    final result = await _authRepository.signInWithGoogle(_selectedRole);
    return result.fold(
      (failure) {
        setError(failure.message);
        return false;
      },
      (usuario) {
        _currentUsuario = usuario;
        _selectedRole = usuario.role;
        setSuccess();
        return true;
      },
    );
  }

  Future<bool> updateProfile({
    required String nombre,
    required String telefono,
    String? tipoDocumento,
    String? numeroDocumento,
  }) async {
    if (_currentUsuario == null) return false;
    setLoading();
    final updated = _currentUsuario is Conductor
        ? (_currentUsuario as Conductor).copyWith(
            displayName: nombre,
            telefono: telefono,
            tipoDocumento: tipoDocumento ?? _currentUsuario!.tipoDocumento,
            numeroDocumento: numeroDocumento ?? _currentUsuario!.numeroDocumento,
          )
        : _currentUsuario is Pasajero
            ? (_currentUsuario as Pasajero).copyWith(
                displayName: nombre,
                telefono: telefono,
                tipoDocumento: tipoDocumento ?? _currentUsuario!.tipoDocumento,
                numeroDocumento: numeroDocumento ?? _currentUsuario!.numeroDocumento,
              )
            : _currentUsuario!.copyWith(
                displayName: nombre,
                telefono: telefono,
                tipoDocumento: tipoDocumento ?? _currentUsuario!.tipoDocumento,
                numeroDocumento: numeroDocumento ?? _currentUsuario!.numeroDocumento,
              );

    final res = await _usuarioRepository.saveUsuario(updated);
    return res.fold(
      (failure) {
        setError(failure.message);
        return false;
      },
      (_) {
        _currentUsuario = updated;
        setSuccess();
        return true;
      },
    );
  }


  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
