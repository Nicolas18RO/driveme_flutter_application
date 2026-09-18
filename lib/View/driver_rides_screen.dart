import 'package:drive_me_application_v02/Models/ride_model.dart';
import 'package:drive_me_application_v02/Models/user_model.dart';
import 'package:drive_me_application_v02/Services/ride_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

class DriverRidesScreen extends StatefulWidget {
  final UserModel userModel;

  const DriverRidesScreen({super.key, required this.userModel});

  @override
  State<DriverRidesScreen> createState() => _DriverRidesScreenState();
}

class _DriverRidesScreenState extends State<DriverRidesScreen> {
  final RideService _rideService = RideService();
  String? _acceptedRideId;
  final MapController _mapController = MapController();

  Future<void> _acceptRide(RideModel ride) async {
    try {
      await _rideService.acceptRide(
        rideId: ride.id,
        driverId: widget.userModel.uid,
        driverEmail: widget.userModel.email,
      );
      setState(() {
        _acceptedRideId = ride.id;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al aceptar viaje: $e')),
        );
      }
    }
  }

  Future<void> _updateStatus(String rideId, RideStatus nextStatus) async {
    await _rideService.updateRideStatus(rideId, nextStatus);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _acceptedRideId == null ? 'Viajes Disponibles 🚕' : 'Viaje en Curso',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xff740f80),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: _acceptedRideId != null
          ? _buildActiveTripView()
          : _buildAvailableRidesList(),
    );
  }

  // Lista de viajes solicitados en tiempo real
  Widget _buildAvailableRidesList() {
    return StreamBuilder<List<RideModel>>(
      stream: _rideService.streamAvailableRides(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final rides = snapshot.data ?? [];

        if (rides.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.directions_car_outlined,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No hay viajes solicitados en este momento',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Espera aquí. Nuevas solicitudes de pasajeros aparecerán automáticamente en tiempo real.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: rides.length,
          itemBuilder: (context, index) {
            final ride = rides[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: Color(0xffffe6d5),
                              child: Icon(Icons.person, color: Color(0xff740f80)),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Pasajero',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                  ),
                                ),
                                Text(
                                  ride.passengerEmail,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          '\$${ride.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        const Icon(Icons.my_location,
                            color: Colors.green, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            ride.originAddress,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            color: Colors.redAccent, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            ride.destAddress,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Chip(
                          avatar: const Icon(Icons.straighten, size: 14),
                          label: Text('${ride.distanceKm} km'),
                        ),
                        const SizedBox(width: 8),
                        Chip(
                          avatar: const Icon(Icons.access_time, size: 14),
                          label: Text('${ride.durationMinutes} min'),
                        ),
                        const Spacer(),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff740f80),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.check, color: Colors.white),
                          label: const Text(
                            'Aceptar',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onPressed: () => _acceptRide(ride),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Vista activa del viaje para el conductor con mapa interactivo
  Widget _buildActiveTripView() {
    return StreamBuilder<RideModel?>(
      stream: _rideService.streamRide(_acceptedRideId!),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final ride = snapshot.data!;

        return Stack(
          children: [
            // Mapa con la ruta
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: ride.origin,
                initialZoom: 14.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.drive_me_application_v02',
                ),
                if (ride.routePoints.isNotEmpty)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: ride.routePoints,
                        strokeWidth: 5.0,
                        color: const Color(0xff740f80),
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: ride.origin,
                      width: 45,
                      height: 45,
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.green,
                        size: 38,
                      ),
                    ),
                    Marker(
                      point: ride.destination,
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

            // Panel inferior de control para el conductor
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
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
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ride.passengerEmail,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                '${ride.distanceKm} km • ~${ride.durationMinutes} min',
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '\$${ride.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (ride.status == RideStatus.accepted) ...[
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent.shade700,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.play_arrow,
                                color: Colors.white),
                            label: const Text(
                              'Iniciar Viaje con Pasajero',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: () =>
                                _updateStatus(ride.id, RideStatus.inProgress),
                          ),
                        ),
                      ] else if (ride.status == RideStatus.inProgress) ...[
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.check_circle_outline,
                                color: Colors.white),
                            label: const Text(
                              'Completar y Cobrar Viaje',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: () =>
                                _updateStatus(ride.id, RideStatus.completed),
                          ),
                        ),
                      ] else if (ride.status == RideStatus.completed) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.check_circle,
                                  color: Colors.green, size: 40),
                              const SizedBox(height: 6),
                              const Text(
                                '¡Viaje finalizado con éxito!',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                'Ganancia: \$${ride.price.toStringAsFixed(2)}',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff740f80),
                            minimumSize: const Size(double.infinity, 44),
                          ),
                          onPressed: () {
                            setState(() {
                              _acceptedRideId = null;
                            });
                          },
                          child: const Text(
                            'Volver a Viajes Disponibles',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
