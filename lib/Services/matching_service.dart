import 'dart:async';
import 'package:drive_me_application_v02/core/constants/app_constants.dart';
import 'package:drive_me_application_v02/core/utils/result.dart';
import 'package:drive_me_application_v02/domain/entities/conductor.dart';
import 'package:drive_me_application_v02/domain/repositories/usuario_repository.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';
import 'package:drive_me_application_v02/services/location_service.dart';

class MatchingService {
  final UsuarioRepository _usuarioRepository;
  final ViajeRepository _viajeRepository;

  MatchingService({
    required UsuarioRepository usuarioRepository,
    required ViajeRepository viajeRepository,
  })  : _usuarioRepository = usuarioRepository,
        _viajeRepository = viajeRepository;

  /// Busca conductores en línea, los ordena por proximidad y notifica al más cercano
  Future<Result<List<Conductor>>> findNearbyDrivers({
    required double originLat,
    required double originLng,
    double radiusKm = AppConstants.matchingRadiusKm,
  }) async {
    final result = await _usuarioRepository.getConductoresDisponibles();
    if (result.isFailure) {
      return Result.failure(result.failure!);
    }

    final conductores = result.data!;
    final List<MapEntry<Conductor, double>> nearbyWithDistance = [];

    for (final conductor in conductores) {
      if (conductor.currentLat != null && conductor.currentLng != null) {
        final dist = LocationService.calculateDistanceKm(
          originLat,
          originLng,
          conductor.currentLat!,
          conductor.currentLng!,
        );

        if (dist <= radiusKm) {
          nearbyWithDistance.add(MapEntry(conductor, dist));
        }
      }
    }

    // Ordenar de menor a mayor distancia (el más cercano primero)
    nearbyWithDistance.sort((a, b) => a.value.compareTo(b.value));

    final sortedConductores = nearbyWithDistance.map((e) => e.key).toList();
    return Result.success(sortedConductores);
  }

  /// Inicia el proceso de asignación/notificación automática para un viaje
  Future<Result<bool>> startMatching({
    required String rideId,
    required double originLat,
    required double originLng,
  }) async {
    final nearbyResult = await findNearbyDrivers(
      originLat: originLat,
      originLng: originLng,
    );

    if (nearbyResult.isFailure) {
      return Result.failure(nearbyResult.failure!);
    }

    final candidates = nearbyResult.data!;
    if (candidates.isEmpty) {
      // No hay conductores disponibles dentro del radio
      return Result.success(false);
    }

    // Notificar al conductor más cercano primero
    final nearestDriver = candidates.first;
    await _viajeRepository.notificarConductor(
      viajeId: rideId,
      conductorId: nearestDriver.uid,
    );

    return Result.success(true);
  }

  /// Si el conductor actual rechaza o se vence el tiempo, notifica al siguiente candidato
  Future<void> notifyNextCandidate({
    required String rideId,
    required List<String> candidateDriverIds,
    required String currentDriverId,
  }) async {
    final currentIndex = candidateDriverIds.indexOf(currentDriverId);
    if (currentIndex >= 0 && currentIndex < candidateDriverIds.length - 1) {
      final nextDriverId = candidateDriverIds[currentIndex + 1];
      await _viajeRepository.notificarConductor(
        viajeId: rideId,
        conductorId: nextDriverId,
      );
    }
  }
}
