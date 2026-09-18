import 'package:drive_me_application_v02/Models/ride_model.dart';
import 'package:drive_me_application_v02/Models/user_model.dart';
import 'package:drive_me_application_v02/Services/ride_service.dart';
import 'package:drive_me_application_v02/Services/routing_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class RequestRideScreen extends StatefulWidget {
  final UserModel userModel;

  const RequestRideScreen({super.key, required this.userModel});

  @override
  State<RequestRideScreen> createState() => _RequestRideScreenState();
}

class _RequestRideScreenState extends State<RequestRideScreen> {
  final MapController _mapController = MapController();
  final RoutingService _routingService = RoutingService();
  final RideService _rideService = RideService();

  // Coordenadas por defecto (Villa de San Diego de Ubaté)
  LatLng _origin = const LatLng(5.3082, -73.8169);
  LatLng? _destination;
  List<LatLng> _routePoints = [];

  bool _isLoadingGps = true;
  bool _isCalculatingRoute = false;
  double _distanceKm = 0.0;
  int _durationMinutes = 0;
  double _fare = 0.0;

  String? _activeRideId;

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    setState(() => _isLoadingGps = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!mounted) return;
      if (!serviceEnabled) {
        setState(() => _isLoadingGps = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (!mounted) return;
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (!mounted) return;
        if (permission == LocationPermission.denied) {
          setState(() => _isLoadingGps = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() => _isLoadingGps = false);
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      final currentLatLng = LatLng(position.latitude, position.longitude);

      setState(() {
        _origin = currentLatLng;
        _isLoadingGps = false;
      });

      _mapController.move(currentLatLng, 15.0);
    } catch (_) {
      if (mounted) setState(() => _isLoadingGps = false);
    }
  }

  Future<void> _onMapTapped(LatLng point) async {
    if (_activeRideId != null) return; // Si ya hay viaje activo no cambiar

    setState(() {
      _destination = point;
      _isCalculatingRoute = true;
    });

    final result = await _routingService.getRoute(_origin, point);

    if (mounted) {
      setState(() {
        _routePoints = result.points;
        _distanceKm = result.distanceKm;
        _durationMinutes = result.durationMinutes;
        _fare = result.price;
        _isCalculatingRoute = false;
      });
    }
  }

  Future<void> _confirmRide() async {
    if (_destination == null) return;

    final newRide = RideModel(
      id: '',
      passengerId: widget.userModel.uid,
      passengerEmail: widget.userModel.email,
      originLat: _origin.latitude,
      originLng: _origin.longitude,
      originAddress: 'Ubicación de recogida',
      destLat: _destination!.latitude,
      destLng: _destination!.longitude,
      destAddress: 'Punto de destino fijado',
      distanceKm: _distanceKm,
      durationMinutes: _durationMinutes,
      price: _fare,
      status: RideStatus.requested,
      routePoints: _routePoints,
    );

    try {
      final rideId = await _rideService.createRide(newRide);
      if (mounted) {
        setState(() {
          _activeRideId = rideId;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al solicitar viaje: $e')),
        );
      }
    }
  }

  Future<void> _cancelActiveRide() async {
    if (_activeRideId == null) return;
    await _rideService.cancelRide(_activeRideId!);
    if (mounted) {
      setState(() {
        _activeRideId = null;
        _destination = null;
        _routePoints = [];
        _fare = 0.0;
        _distanceKm = 0.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Solicitar Viaje 🚕',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xff740f80),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Mapa de OpenStreetMap
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _origin,
              initialZoom: 14.0,
              onTap: (tapPosition, point) => _onMapTapped(point),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.drive_me_application_v02',
              ),
              if (_routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _routePoints,
                      strokeWidth: 5.0,
                      color: const Color(0xFFBD11DF),
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  // Marcador de origen (Verde)
                  Marker(
                    point: _origin,
                    width: 45,
                    height: 45,
                    child: const Icon(
                      Icons.my_location,
                      color: Colors.green,
                      size: 38,
                    ),
                  ),
                  // Marcador de destino (Rojo)
                  if (_destination != null)
                    Marker(
                      point: _destination!,
                      width: 45,
                      height: 45,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.redAccent,
                        size: 45,
                      ),
                    ),
                ],
              ),
            ],
          ),

          // Banner superior informativo
          if (_activeRideId == null)
            Positioned(
              top: 15,
              left: 20,
              right: 20,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.touch_app, color: Color(0xff740f80)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _destination == null
                            ? 'Toca en el mapa para marcar tu destino'
                            : 'Destino fijado. Puedes tocar otro punto para cambiar.',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Botón flotante para recentrar GPS
          Positioned(
            right: 16,
            bottom: _activeRideId != null ? 220 : 180,
            child: FloatingActionButton.small(
              heroTag: 'gps_button',
              backgroundColor: Colors.white,
              onPressed: _determinePosition,
              child: _isLoadingGps
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.gps_fixed, color: Color(0xff740f80)),
            ),
          ),

          // Panel inferior
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _activeRideId != null
                ? _buildActiveRideStream()
                : _buildTripSelectionSheet(),
          ),
        ],
      ),
    );
  }

  // Panel para previsualizar distancia, precio y confirmar
  Widget _buildTripSelectionSheet() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, -3),
          )
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isCalculatingRoute)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(width: 15),
                      Text(
                        'Calculando ruta y tarifa...',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              )
            else if (_destination == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  children: [
                    Icon(Icons.directions_car, color: Color(0xff740f80), size: 30),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Elige tu destino en el mapa para ver la tarifa y pedir tu auto.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tarifa Estimada',
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                      Text(
                        '\$${_fare.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Color(0xff740f80),
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Chip(
                        avatar: const Icon(Icons.straighten, size: 16),
                        label: Text('$_distanceKm km'),
                      ),
                      const SizedBox(width: 6),
                      Chip(
                        avatar: const Icon(Icons.access_time, size: 16),
                        label: Text('$_durationMinutes min'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff740f80),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: _confirmRide,
                  child: const Text(
                    'Confirmar y Solicitar Viaje',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Panel de estado en vivo del viaje
  Widget _buildActiveRideStream() {
    return StreamBuilder<RideModel?>(
      stream: _rideService.streamRide(_activeRideId!),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data == null) {
          return Container(
            color: Colors.white,
            padding: const EdgeInsets.all(24),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        final ride = snapshot.data!;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, -3),
              )
            ],
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      ride.status.labelSpanish,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff740f80),
                      ),
                    ),
                    if (ride.status == RideStatus.requested)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (ride.status == RideStatus.requested) ...[
                  const Text(
                    'Notificando a conductores cercanos... mantén la aplicación abierta.',
                    style: TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      minimumSize: const Size(double.infinity, 44),
                    ),
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Cancelar Solicitud'),
                    onPressed: _cancelActiveRide,
                  ),
                ] else if (ride.status == RideStatus.accepted) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.directions_car, color: Colors.green),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '¡Conductor asignado!',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              Text(
                                ride.driverEmail ?? 'Conductor de DriveMe',
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (ride.status == RideStatus.inProgress) ...[
                  const Text(
                    'En camino al destino. ¡Buen viaje!',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ] else if (ride.status == RideStatus.completed) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.purple.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.check_circle,
                            color: Color(0xff740f80), size: 36),
                        const SizedBox(height: 6),
                        const Text(
                          '¡Has llegado a tu destino!',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'Total a pagar: \$${ride.price.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff740f80),
                      minimumSize: const Size(double.infinity, 44),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Volver al Inicio',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ] else if (ride.status == RideStatus.cancelled) ...[
                  const Text(
                    'El viaje ha sido cancelado.',
                    style: TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _activeRideId = null;
                        _destination = null;
                        _routePoints = [];
                      });
                    },
                    child: const Text('Entendido'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
