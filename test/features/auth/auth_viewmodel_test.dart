import 'dart:async';
import 'package:drive_me_application_v02/core/errors/failures.dart';
import 'package:drive_me_application_v02/core/utils/result.dart';
import 'package:drive_me_application_v02/core/utils/view_state.dart';
import 'package:drive_me_application_v02/domain/entities/conductor.dart';
import 'package:drive_me_application_v02/domain/entities/contacto.dart';
import 'package:drive_me_application_v02/domain/entities/usuario.dart';
import 'package:drive_me_application_v02/domain/repositories/auth_repository.dart';
import 'package:drive_me_application_v02/domain/repositories/usuario_repository.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

// Fake implementations for fast and deterministic unit testing
class FakeAuthRepository implements AuthRepository {
  final StreamController<Usuario?> _authStateController = StreamController<Usuario?>.broadcast();
  Usuario? _mockUser;
  bool _mockEmailVerified = false;
  bool shouldFail = false;
  String errorMessage = 'Error simulado de autenticación';

  void emitUser(Usuario? user) {
    _mockUser = user;
    _authStateController.add(user);
  }

  void setEmailVerified(bool verified) {
    _mockEmailVerified = verified;
  }

  @override
  Stream<Usuario?> authStateChanges() => _authStateController.stream;

  @override
  Usuario? get currentUsuario => _mockUser;

  @override
  bool get isEmailVerified => _mockEmailVerified;

  @override
  Future<Result<bool>> checkEmailVerified() async {
    if (shouldFail) return Result.failure(ServerFailure(errorMessage));
    return Result.success(_mockEmailVerified);
  }

  @override
  Future<Result<void>> sendEmailVerification() async {
    if (shouldFail) return Result.failure(ServerFailure(errorMessage));
    return Result.success(null);
  }

  @override
  Future<Result<void>> reloadUser() async {
    if (shouldFail) return Result.failure(ServerFailure(errorMessage));
    return Result.success(null);
  }

  @override
  Future<Result<Usuario>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (shouldFail) return Result.failure(AuthFailure(errorMessage));
    final user = Usuario(
      uid: 'uid-test-123',
      email: email,
      displayName: 'Usuario Ubaté',
      role: UserRole.pasajero,
    );
    _mockUser = user;
    return Result.success(user);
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
    if (shouldFail) return Result.failure(AuthFailure(errorMessage));
    final user = rol == UserRole.conductor
        ? Conductor(
            uid: 'uid-conductor-123',
            email: email,
            displayName: nombre,
            telefono: telefono,
            tipoDocumento: tipoDocumento ?? 'CC',
            numeroDocumento: numeroDocumento ?? '',
            empresaTaxi: empresaTaxi ?? 'Cootransubaté',
            numeroMovil: numeroMovil ?? '001',
            vehicleModel: vehicleModel,
            vehiclePlate: vehiclePlate,
            vehicleColor: vehicleColor ?? 'Amarillo Taxi Oficial',
          )
        : Usuario(
            uid: 'uid-pasajero-123',
            email: email,
            displayName: nombre,
            telefono: telefono,
            tipoDocumento: tipoDocumento ?? 'CC',
            numeroDocumento: numeroDocumento ?? '',
            role: rol,
          );
    _mockUser = user;
    return Result.success(user);
  }

  @override
  Future<Result<void>> sendPasswordResetEmail(String email) async {
    if (shouldFail) return Result.failure(AuthFailure(errorMessage));
    return Result.success(null);
  }

  @override
  Future<Result<Usuario>> signInWithGoogle(UserRole rol) async {
    if (shouldFail) return Result.failure(AuthFailure(errorMessage));
    final user = Usuario(
      uid: 'google-uid-123',
      email: 'google@driveme.com',
      displayName: 'Usuario Google',
      role: rol,
    );
    _mockUser = user;
    return Result.success(user);
  }

  @override
  Future<Result<void>> signOut() async {
    if (shouldFail) return Result.failure(ServerFailure(errorMessage));
    _mockUser = null;
    return Result.success(null);
  }

  void dispose() {
    _authStateController.close();
  }
}

class FakeUsuarioRepository implements UsuarioRepository {
  final Map<String, Usuario> _usuariosDb = {};
  final List<Contacto> _contactosDb = [];
  bool shouldFail = false;

  @override
  Future<Result<Usuario>> getUsuario(String uid) async {
    if (shouldFail) return Result.failure(const ServerFailure('Error al leer usuario'));
    final u = _usuariosDb[uid];
    if (u != null) return Result.success(u);
    return Result.failure(const NotFoundFailure('Usuario no encontrado'));
  }

  @override
  Future<Result<void>> saveUsuario(Usuario usuario) async {
    if (shouldFail) return Result.failure(const ServerFailure('Error al guardar usuario'));
    _usuariosDb[usuario.uid] = usuario;
    return Result.success(null);
  }

  @override
  Future<Result<void>> updateRol(String uid, UserRole rol) async => Result.success(null);

  @override
  Future<Result<void>> updateOnlineStatus(String uid, bool isOnline) async => Result.success(null);

  @override
  Future<Result<void>> updateLocation({
    required String uid,
    required double latitude,
    required double longitude,
  }) async =>
      Result.success(null);

  @override
  Future<Result<List<Conductor>>> getConductoresDisponibles() async => Result.success([]);

  @override
  Stream<Usuario?> streamUsuario(String uid) => Stream.value(_usuariosDb[uid]);

  @override
  Future<Result<List<Contacto>>> getContactos(String userId) async =>
      Result.success(List.from(_contactosDb));

  @override
  Future<Result<Contacto>> addContacto(String userId, Contacto contacto) async {
    _contactosDb.add(contacto);
    return Result.success(contacto);
  }

  @override
  Future<Result<void>> deleteContacto(String userId, String contactoId) async {
    _contactosDb.removeWhere((c) => c.id == contactoId);
    return Result.success(null);
  }
}

void main() {
  late FakeAuthRepository fakeAuthRepo;
  late FakeUsuarioRepository fakeUsuarioRepo;
  late AuthViewModel authViewModel;

  setUp(() {
    fakeAuthRepo = FakeAuthRepository();
    fakeUsuarioRepo = FakeUsuarioRepository();
    authViewModel = AuthViewModel(
      authRepository: fakeAuthRepo,
      usuarioRepository: fakeUsuarioRepo,
    );
  });

  tearDown(() {
    authViewModel.dispose();
    fakeAuthRepo.dispose();
  });

  group('AuthViewModel - Initial State & Role Selection', () {
    test('Estado inicial debe ser idle, sin usuario y con rol pasajero por defecto', () {
      expect(authViewModel.state, equals(ViewState.idle));
      expect(authViewModel.isAuthenticated, isFalse);
      expect(authViewModel.currentUsuario, isNull);
      expect(authViewModel.selectedRole, equals(UserRole.pasajero));
      expect(authViewModel.isEmailVerified, isFalse);
    });

    test('setRole debe actualizar selectedRole y notificar listeners', () {
      authViewModel.setRole(UserRole.conductor);
      expect(authViewModel.selectedRole, equals(UserRole.conductor));

      authViewModel.setRole(UserRole.pasajero);
      expect(authViewModel.selectedRole, equals(UserRole.pasajero));
    });
  });

  group('AuthViewModel - Login Workflow', () {
    test('login exitoso actualiza currentUsuario y estado a ViewState.success', () async {
      final success = await authViewModel.login(
        email: 'test@ubate.edu.co',
        password: 'password123',
      );

      expect(success, isTrue);
      expect(authViewModel.state, equals(ViewState.success));
      expect(authViewModel.isAuthenticated, isTrue);
      expect(authViewModel.currentUsuario?.email, equals('test@ubate.edu.co'));
    });

    test('login con credenciales inválidas establece ViewState.error y mensaje explicativo', () async {
      fakeAuthRepo.shouldFail = true;
      fakeAuthRepo.errorMessage = 'Contraseña incorrecta';

      final success = await authViewModel.login(
        email: 'test@ubate.edu.co',
        password: 'wrong_password',
      );

      expect(success, isFalse);
      expect(authViewModel.state, equals(ViewState.error));
      expect(authViewModel.errorMessage, equals('Contraseña incorrecta'));
      expect(authViewModel.isAuthenticated, isFalse);
    });
  });

  group('AuthViewModel - Register Workflow', () {
    test('register como pasajero crea usuario y pasa a ViewState.success', () async {
      authViewModel.setRole(UserRole.pasajero);
      final success = await authViewModel.register(
        email: 'pasajero@ubate.co',
        password: 'securePass123',
        nombre: 'Carlos Pasajero',
        telefono: '3101234567',
      );

      expect(success, isTrue);
      expect(authViewModel.state, equals(ViewState.success));
      expect(authViewModel.currentUsuario?.displayName, equals('Carlos Pasajero'));
      expect(authViewModel.currentUsuario?.isPasajero, isTrue);
    });

    test('register como conductor guarda taxi amarillo, empresa y móvil oficial', () async {
      authViewModel.setRole(UserRole.conductor);
      final success = await authViewModel.register(
        email: 'conductor@ubate.co',
        password: 'securePass123',
        nombre: 'Pedro Conductor',
        telefono: '3119876543',
        tipoDocumento: 'CC',
        numeroDocumento: '1070987654',
        vehicleModel: 'Renault Logan Taxi',
        vehiclePlate: 'WDF-123',
        empresaTaxi: 'Cootransubaté',
        numeroMovil: 'Móvil 015',
      );

      expect(success, isTrue);
      expect(authViewModel.state, equals(ViewState.success));
      expect(authViewModel.currentUsuario, isA<Conductor>());
      final conductor = authViewModel.currentUsuario as Conductor;
      expect(conductor.vehiclePlate, equals('WDF-123'));
      expect(conductor.empresaTaxi, equals('Cootransubaté'));
      expect(conductor.numeroMovil, equals('Móvil 015'));
      expect(conductor.vehicleColor, equals('Amarillo Taxi Oficial'));
      expect(conductor.tipoDocumento, equals('CC'));
      expect(conductor.numeroDocumento, equals('1070987654'));
    });
  });

  group('AuthViewModel - Email Verification & Profile Update', () {
    test('reloadAndCheckEmailVerification actualiza estado de verificación', () async {
      fakeAuthRepo.setEmailVerified(true);
      final verified = await authViewModel.reloadAndCheckEmailVerification();

      expect(verified, isTrue);
      expect(authViewModel.isEmailVerified, isTrue);
    });

    test('updateProfile modifica nombre, telefono y documento de identidad', () async {
      await authViewModel.login(email: 'demo@ubate.co', password: '123');

      final updateSuccess = await authViewModel.updateProfile(
        nombre: 'Nombre Actualizado',
        telefono: '3157778899',
        tipoDocumento: 'TI',
        numeroDocumento: '1070555444',
      );

      expect(updateSuccess, isTrue);
      expect(authViewModel.currentUsuario?.displayName, equals('Nombre Actualizado'));
      expect(authViewModel.currentUsuario?.telefono, equals('3157778899'));
      expect(authViewModel.currentUsuario?.tipoDocumento, equals('TI'));
      expect(authViewModel.currentUsuario?.numeroDocumento, equals('1070555444'));
    });

    test('sendPasswordResetEmail exitoso devuelve true', () async {
      final sent = await authViewModel.sendPasswordResetEmail('usuario@ubate.co');
      expect(sent, isTrue);
      expect(authViewModel.state, equals(ViewState.success));
    });

    test('sendPasswordResetEmail fallido establece ViewState.error', () async {
      fakeAuthRepo.shouldFail = true;
      final sent = await authViewModel.sendPasswordResetEmail('desconocido@ubate.co');
      expect(sent, isFalse);
      expect(authViewModel.state, equals(ViewState.error));
      expect(authViewModel.errorMessage, isNotNull);
    });

    test('loginWithGoogle exitoso asigna usuario y rol seleccionado', () async {
      authViewModel.setRole(UserRole.conductor);
      final success = await authViewModel.loginWithGoogle();
      expect(success, isTrue);
      expect(authViewModel.currentUsuario?.email, equals('google@driveme.com'));
      expect(authViewModel.currentUsuario?.role, equals(UserRole.conductor));
      expect(authViewModel.state, equals(ViewState.success));
    });

    test('logout limpia currentUsuario y vuelve a ViewState.idle', () async {
      await authViewModel.login(email: 'demo@ubate.co', password: '123');
      expect(authViewModel.isAuthenticated, isTrue);

      await authViewModel.logout();
      expect(authViewModel.isAuthenticated, isFalse);
      expect(authViewModel.currentUsuario, isNull);
      expect(authViewModel.state, equals(ViewState.idle));
    });
  });
}
