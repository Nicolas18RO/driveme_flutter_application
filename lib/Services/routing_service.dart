import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RouteResult {
  final List<LatLng> points;
  final double distanceKm;
  final int durationMinutes;
  final double price;

  RouteResult({
    required this.points,
    required this.distanceKm,
    required this.durationMinutes,
    required this.price,
  });
}

class RoutingService {
  // Constantes de tarifa por defecto
  static const double baseFare = 1.50;
  static const double perKmFare = 0.80;
  static const double perMinuteFare = 0.20;
  static const double minimumFare = 3.00;

  // Calcular tarifa estimada
  static double calculateFare(double distanceKm, int durationMinutes) {
    final estimated = baseFare +
        (distanceKm * perKmFare) +
        (durationMinutes * perMinuteFare);
    return max(minimumFare, (estimated * 100).roundToDouble() / 100.0);
  }

  // Obtener ruta por calles usando OSRM (100% gratuito, sin API key)
  Future<RouteResult> getRoute(LatLng origin, LatLng destination) async {
    try {
      // OSRM espera {lon},{lat};{lon},{lat}
      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '${origin.longitude},${origin.latitude};'
        '${destination.longitude},${destination.latitude}'
        '?overview=full&geometries=geojson',
      );

      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['code'] == 'Ok' &&
            data['routes'] != null &&
            (data['routes'] as List).isNotEmpty) {
          final route = data['routes'][0];
          final double distanceMeters = (route['distance'] as num).toDouble();
          final double durationSeconds = (route['duration'] as num).toDouble();

          final double distanceKm =
              (distanceMeters / 1000.0 * 10).roundToDouble() / 10.0;
          final int durationMinutes = max(1, (durationSeconds / 60.0).ceil());

          final coords = route['geometry']['coordinates'] as List;
          final List<LatLng> polyline = coords.map((c) {
            final lon = (c[0] as num).toDouble();
            final lat = (c[1] as num).toDouble();
            return LatLng(lat, lon);
          }).toList();

          final price = calculateFare(distanceKm, durationMinutes);

          return RouteResult(
            points: polyline,
            distanceKm: distanceKm,
            durationMinutes: durationMinutes,
            price: price,
          );
        }
      }
    } catch (_) {
      // Si falla la red o el servicio OSRM, fallback a cálculo directo
    }

    // Fallback con distancia directa
    final distanceKm = _directDistanceKm(origin, destination);
    final durationMinutes = max(2, (distanceKm * 2.5).ceil());
    final price = calculateFare(distanceKm, durationMinutes);

    return RouteResult(
      points: [origin, destination],
      distanceKm: distanceKm,
      durationMinutes: durationMinutes,
      price: price,
    );
  }

  // Fórmula de Haversine para distancia en línea recta en caso de fallback
  double _directDistanceKm(LatLng p1, LatLng p2) {
    const r = 6371; // Radio de la Tierra en km
    final dLat = (p2.latitude - p1.latitude) * pi / 180;
    final dLon = (p2.longitude - p1.longitude) * pi / 180;
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(p1.latitude * pi / 180) *
            cos(p2.latitude * pi / 180) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return (r * c * 10).roundToDouble() / 10.0;
  }
}
