import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class BaseMapView extends StatelessWidget {
  final MapController? mapController;
  final LatLng initialCenter;
  final double initialZoom;
  final LatLng? origin;
  final LatLng? destination;
  final LatLng? driverPosition;
  final List<LatLng> routePoints;
  final void Function(LatLng)? onTap;
  final bool showRecenterButton;

  const BaseMapView({
    super.key,
    this.mapController,
    required this.initialCenter,
    this.initialZoom = 15.0,
    this.origin,
    this.destination,
    this.driverPosition,
    this.routePoints = const [],
    this.onTap,
    this.showRecenterButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final markers = <Marker>[];

    // Marcador de origen (Pasajero o Punto de partida)
    if (origin != null) {
      markers.add(
        Marker(
          point: origin!,
          width: 44,
          height: 44,
          child: const Icon(
            Icons.my_location,
            color: Colors.blueAccent,
            size: 34,
          ),
        ),
      );
    }

    // Marcador de destino
    if (destination != null) {
      markers.add(
        Marker(
          point: destination!,
          width: 44,
          height: 44,
          child: const Icon(
            Icons.location_on,
            color: Colors.redAccent,
            size: 40,
          ),
        ),
      );
    }

    // Marcador del conductor (Vehículo)
    if (driverPosition != null) {
      markers.add(
        Marker(
          point: driverPosition!,
          width: 44,
          height: 44,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.amber.shade700,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(6),
            child: const Icon(
              Icons.directions_car,
              color: Colors.white,
              size: 26,
            ),
          ),
        ),
      );
    }

    return Stack(
      children: [
        FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter: initialCenter,
            initialZoom: initialZoom,
            onTap: onTap != null ? (_, point) => onTap!(point) : null,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.driveme.driveme_flutter_application',
            ),
            if (routePoints.isNotEmpty)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: routePoints,
                    strokeWidth: 4.5,
                    color: Colors.deepPurple,
                  ),
                ],
              ),
            MarkerLayer(markers: markers),
          ],
        ),
        if (showRecenterButton && mapController != null)
          Positioned(
            right: 16,
            bottom: 20,
            child: FloatingActionButton.small(
              heroTag: 'recenter_fab_${key.hashCode}',
              backgroundColor: Colors.white,
              foregroundColor: Colors.black87,
              onPressed: () {
                final target = driverPosition ?? origin ?? initialCenter;
                mapController?.move(target, 15.0);
              },
              child: const Icon(Icons.my_location),
            ),
          ),
      ],
    );
  }
}
