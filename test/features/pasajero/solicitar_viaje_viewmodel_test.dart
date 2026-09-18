import 'package:drive_me_application_v02/core/errors/failures.dart';
import 'package:drive_me_application_v02/core/utils/result.dart';
import 'package:drive_me_application_v02/core/utils/view_state.dart';
import 'package:drive_me_application_v02/domain/entities/calificacion.dart';
import 'package:drive_me_application_v02/domain/entities/conductor.dart';
import 'package:drive_me_application_v02/domain/entities/contacto.dart';
import 'package:drive_me_application_v02/domain/entities/ubicacion.dart';
import 'package:drive_me_application_v02/domain/entities/usuario.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:drive_me_application_v02/domain/repositories/usuario_repository.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';
import 'package:drive_me_application_v02/features/pasajero/viewmodel/solicitar_viaje_viewmodel.dart';
import 'package:drive_me_application_v02/services/location_service.dart';
import 'package:drive_me_application_v02/services/matching_service.dart';
import 'package:drive_me_application_v02/services/tarifa_service.dart';
import 'package:flutter_test/flutter_test.dart';

// Fake implementaciones para pruebas sin depender de emuladores ni Firebase
class FakeViajeRepository implements ViajeRepository {
  bool shouldFail = false;
  String returnedRideId = 'ride-test-123';

  @override
  Future<Result<String>> crearViaje(Viaje viaje) async {
    if (shouldFail) {
      return Result.failure(const ServerFailure('Error simulado al crear viaje'));
    }
    return Result.success(returnedRideId);
  }

  @override
  Future<Result<void>> aceptarViaje({
    required String viajeId,
    required String driverId,
    required String driverEmail,
    String? driverName,
  }) async =>
      Result.success(null);

  @override
  Future<Result<void>> actualizarEstadoViaje({
    required String viajeId,
    required RideStatus status,
  }) async =>
      Result.success(null);

  @override
  Future<Result<void>> calificarViaje(Calificacion calificacion) async =>
      Result.success(null);

  @override
  Future<Result<void>> cancelarViaje(String viajeId) async =>
      Result.success(null);

  @override
  Future<Result<List<Viaje>>> getHistorialConductor(String driverId) async =>
      Result.success([]);

  @override
  Future<Result<List<Viaje>>> getHistorialPasajero(String passengerId) async =>
      Result.success([]);

  @override
  Future<Result<void>> notificarConductor({
    required String viajeId,
    required String conductorId,
  }) async =>
      Result.success(null);

  @override
  Future<Result<void>> simularAceptacionConductorDemo(String viajeId) async =>
      Result.success(null);

  @override
  Stream<List<Viaje>> streamSolicitudesParaConductor(String conductorId) =>
      const Stream.empty();

  @override
  Stream<Viaje?> streamViaje(String viajeId) => const Stream.empty();

  @override
  Stream<List<Viaje>> streamViajesDisponibles() => const Stream.empty();
}

class FakeUsuarioRepository implements UsuarioRepository {
  @override
  Future<Result<List<Conductor>>> getConductoresDisponibles() async =>
      Result.success([]);

  @override
  Future<Result<Usuario>> getUsuario(String uid) async =>
      Result.failure(const NotFoundFailure());

  @override
  Future<Result<void>> saveUsuario(Usuario usuario) async =>
      Result.success(null);

  @override
  Stream<Usuario?> streamUsuario(String uid) => const Stream.empty();

  @override
  Future<Result<void>> updateLocation({
    required String uid,
    required double latitude,
    required double longitude,
  }) async =>
      Result.success(null);

  @override
  Future<Result<void>> updateOnlineStatus(String uid, bool isOnline) async =>
      Result.success(null);

  @override
  Future<Result<void>> updateRol(String uid, UserRole rol) async =>
      Result.success(null);

  @override
  Future<Result<List<Contacto>>> getContactos(String userId) async =>
      Result.success([]);

  @override
  Future<Result<Contacto>> addContacto(String userId, Contacto contacto) async =>
      Result.success(contacto);

  @override
  Future<Result<void>> deleteContacto(String userId, String contactoId) async =>
      Result.success(null);
}

class FakeMatchingService extends MatchingService {
  FakeMatchingService({required super.usuarioRepository, required super.viajeRepository});

  @override
  Future<Result<bool>> startMatching({
    required String rideId,
    required double originLat,
    required double originLng,
  }) async {
    return Result.success(true);
  }
}

class FakeLocationService extends LocationService {
  @override
  Future<String> getAddressFromCoordinates(double lat, double lng) async {
    return 'Calle Falsa 123';
  }
}

void main() {
  late FakeViajeRepository fakeViajeRepository;
  late TarifaService tarifaService;
  late FakeLocationService fakeLocationService;
  late FakeMatchingService fakeMatchingService;
  late SolicitarViajeViewModel viewModel;

  setUp(() {
    fakeViajeRepository = FakeViajeRepository();
    tarifaService = const TarifaService();
    fakeLocationService = FakeLocationService();
    fakeMatchingService = FakeMatchingService(
      usuarioRepository: FakeUsuarioRepository(),
      viajeRepository: fakeViajeRepository,
    );

    viewModel = SolicitarViajeViewModel(
      viajeRepository: fakeViajeRepository,
      tarifaService: tarifaService,
      matchingService: fakeMatchingService,
      locationService: fakeLocationService,
    );
  });

  group('SolicitarViajeViewModel Unit Tests', () {
    test('Estado inicial debe ser Idle y sin destino definido', () {
      expect(viewModel.state, equals(ViewState.idle));
      expect(viewModel.origin, isNull);
      expect(viewModel.destination, isNull);
      expect(viewModel.canRequest, isFalse);
      expect(viewModel.selectedVehicleType, equals('Estándar'));
    });

    test('Definir origen y destino calcula tarifa y habilita canRequest', () async {
      const origin = Ubicacion(
        latitude: 4.6097,
        longitude: -74.0817,
        address: 'Plaza de Bolívar',
      );
      const destination = Ubicacion(
        latitude: 4.6500,
        longitude: -74.0500,
        address: 'Zona T',
      );

      await viewModel.setOrigin(origin);
      await viewModel.setDestination(destination);

      expect(viewModel.origin, equals(origin));
      expect(viewModel.destination, equals(destination));
      expect(viewModel.estimatedTarifa, isNotNull);
      expect(viewModel.estimatedTarifa!.precioTotal, greaterThan(0));
      expect(viewModel.canRequest, isTrue);
      expect(viewModel.state, equals(ViewState.success));
    });

    test('Cambiar tipo de vehículo recalcula la tarifa', () async {
      const origin = Ubicacion(latitude: 4.6097, longitude: -74.0817, address: 'A');
      const destination = Ubicacion(latitude: 4.6500, longitude: -74.0500, address: 'B');

      await viewModel.setOrigin(origin);
      await viewModel.setDestination(destination);
      final precioEstandar = viewModel.estimatedTarifa!.precioTotal;

      viewModel.setVehicleType('Confort');
      final precioConfort = viewModel.estimatedTarifa!.precioTotal;

      expect(precioConfort, greaterThanOrEqualTo(precioEstandar));
    });

    test('requestRide exitoso transiciona a ViewState.success y devuelve rideId', () async {
      const origin = Ubicacion(latitude: 4.6097, longitude: -74.0817, address: 'A');
      const destination = Ubicacion(latitude: 4.6500, longitude: -74.0500, address: 'B');

      await viewModel.setOrigin(origin);
      await viewModel.setDestination(destination);

      final rideId = await viewModel.requestRide(
        passengerId: 'passenger-1',
        passengerEmail: 'pasajero@driveme.com',
        passengerName: 'Carlos',
      );

      expect(rideId, equals('ride-test-123'));
      expect(viewModel.createdRideId, equals('ride-test-123'));
      expect(viewModel.state, equals(ViewState.success));
    });

    test('requestRide con error en repositorio transiciona a ViewState.error', () async {
      fakeViajeRepository.shouldFail = true;

      const origin = Ubicacion(latitude: 4.6097, longitude: -74.0817, address: 'A');
      const destination = Ubicacion(latitude: 4.6500, longitude: -74.0500, address: 'B');

      await viewModel.setOrigin(origin);
      await viewModel.setDestination(destination);

      final rideId = await viewModel.requestRide(
        passengerId: 'passenger-1',
        passengerEmail: 'pasajero@driveme.com',
      );

      expect(rideId, isNull);
      expect(viewModel.state, equals(ViewState.error));
      expect(viewModel.errorMessage, isNotNull);
    });
  });
}
