import 'dart:math';
import 'package:drive_me_application_v02/core/constants/app_constants.dart';
import 'package:drive_me_application_v02/domain/entities/tarifa.dart';

class TarifaService {
  final double baseFare;
  final double perKmFare;
  final double perMinuteFare;
  final double minimumFare;

  const TarifaService({
    this.baseFare = AppConstants.baseFare,
    this.perKmFare = AppConstants.perKmFare,
    this.perMinuteFare = AppConstants.perMinuteFare,
    this.minimumFare = AppConstants.minimumFare,
  });

  Tarifa calcularTarifa({
    required double distanciaKm,
    required int duracionMinutos,
    double surgeMultiplier = 1.0,
  }) {
    final rawEstimate = (baseFare +
            (distanciaKm * perKmFare) +
            (duracionMinutos * perMinuteFare)) *
        surgeMultiplier;

    // Redondear a la centena más cercana en COP (ej. $6.400, $7.500)
    final precioFinal = max(minimumFare, ((rawEstimate / 100).round() * 100).toDouble());

    return Tarifa(
      precioTotal: precioFinal,
      distanciaKm: (distanciaKm * 10).roundToDouble() / 10.0,
      duracionMinutos: max(1, duracionMinutos),
      tarifaBase: baseFare,
    );
  }
}
