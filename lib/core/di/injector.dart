import 'package:drive_me_application_v02/data/datasources/firebase_auth_datasource.dart';
import 'package:drive_me_application_v02/data/datasources/firestore_datasource.dart';
import 'package:drive_me_application_v02/data/repositories/auth_repository_impl.dart';
import 'package:drive_me_application_v02/data/repositories/usuario_repository_impl.dart';
import 'package:drive_me_application_v02/data/repositories/viaje_repository_impl.dart';
import 'package:drive_me_application_v02/domain/repositories/auth_repository.dart';
import 'package:drive_me_application_v02/domain/repositories/usuario_repository.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';
import 'package:drive_me_application_v02/services/location_service.dart';
import 'package:drive_me_application_v02/services/matching_service.dart';
import 'package:drive_me_application_v02/services/notification_service.dart';
import 'package:drive_me_application_v02/services/realtime_service.dart';
import 'package:drive_me_application_v02/services/tarifa_service.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

Future<void> setupLocator() async {
  // --- Data Sources ---
  getIt.registerLazySingleton<FirebaseAuthDataSource>(() => FirebaseAuthDataSource());
  getIt.registerLazySingleton<FirestoreDataSource>(() => FirestoreDataSource());

  // --- Repositories ---
  getIt.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(
        authDataSource: getIt<FirebaseAuthDataSource>(),
        firestoreDataSource: getIt<FirestoreDataSource>(),
      ));

  getIt.registerLazySingleton<UsuarioRepository>(() => UsuarioRepositoryImpl(
        firestoreDataSource: getIt<FirestoreDataSource>(),
      ));

  getIt.registerLazySingleton<ViajeRepository>(() => ViajeRepositoryImpl(
        firestoreDataSource: getIt<FirestoreDataSource>(),
      ));

  // --- Services ---
  getIt.registerLazySingleton<LocationService>(() => LocationService());
  getIt.registerLazySingleton<TarifaService>(() => const TarifaService());
  getIt.registerLazySingleton<NotificationService>(() => NotificationService());

  getIt.registerLazySingleton<MatchingService>(() => MatchingService(
        usuarioRepository: getIt<UsuarioRepository>(),
        viajeRepository: getIt<ViajeRepository>(),
      ));

  getIt.registerLazySingleton<RealtimeService>(() => RealtimeService(
        viajeRepository: getIt<ViajeRepository>(),
        usuarioRepository: getIt<UsuarioRepository>(),
      ));
}
