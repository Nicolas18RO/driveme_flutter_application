import 'dart:math';
import 'package:drive_me_application_v02/core/errors/failures.dart';
import 'package:drive_me_application_v02/core/utils/result.dart';
import 'package:drive_me_application_v02/domain/entities/ubicacion.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  // Verificar y solicitar permisos de ubicación
  Future<Result<bool>> checkAndRequestPermission() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return Result.failure(const LocationFailure('Los servicios de ubicación (GPS) están desactivados'));
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return Result.failure(const PermissionFailure('Permiso de ubicación denegado'));
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return Result.failure(const PermissionFailure(
          'Permisos de ubicación denegados permanentemente. Por favor actívalos en Ajustes.',
        ));
      }

      return Result.success(true);
    } catch (e) {
      return Result.failure(LocationFailure('Error al verificar permisos: $e'));
    }
  }

  // Obtener la posición actual
  Future<Result<Ubicacion>> getCurrentLocation() async {
    final permResult = await checkAndRequestPermission();
    if (permResult.isFailure) {
      return Result.failure(permResult.failure!);
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      String address = 'Ubicación actual';
      try {
        final placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final street = p.street ?? '';
          final subLocality = p.subLocality ?? '';
          final locality = p.locality ?? '';
          address = [street, subLocality, locality]
              .where((s) => s.trim().isNotEmpty)
              .join(', ');
          if (address.isEmpty) address = 'Ubicación actual (${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)})';
        }
      } catch (_) {
        address = 'Coordenadas: ${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}';
      }

      return Result.success(Ubicacion(
        latitude: pos.latitude,
        longitude: pos.longitude,
        address: address,
      ));
    } catch (e) {
      return Result.failure(LocationFailure('No se pudo obtener la posición GPS: $e'));
    }
  }

  // Stream continuo de posición (para conductor o seguimiento en tiempo real)
  Stream<Position> streamLocation({int distanceFilter = 10}) {
    return Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilter,
      ),
    );
  }

  // Geocodificación inversa a partir de coordenadas
  Future<String> getAddressFromCoordinates(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final street = p.street ?? '';
        final subLocality = p.subLocality ?? '';
        final locality = p.locality ?? '';
        final formatted = [street, subLocality, locality]
            .where((s) => s.trim().isNotEmpty)
            .join(', ');
        return formatted.isNotEmpty ? formatted : 'Ubicación ($lat, $lng)';
      }
    } catch (_) {}
    return 'Ubicación ($lat, $lng)';
  }

  // Distancia en línea recta (Haversine) en kilómetros
  static double calculateDistanceKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0; // Radio de la tierra en km
    final dLat = (lat2 - lat1) * pi / 180.0;
    final dLon = (lon2 - lon1) * pi / 180.0;

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180.0) *
            cos(lat2 * pi / 180.0) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return (r * c * 100).roundToDouble() / 100.0;
  }
}
