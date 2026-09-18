import 'package:drive_me_application_v02/core/constants/app_constants.dart';
import 'package:drive_me_application_v02/core/di/injector.dart';
import 'package:drive_me_application_v02/core/utils/formato_moneda.dart';
import 'package:drive_me_application_v02/core/widgets/base_map_view.dart';
import 'package:drive_me_application_v02/core/widgets/custom_button.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:drive_me_application_v02/features/pasajero/viewmodel/solicitar_viaje_viewmodel.dart';
import 'package:drive_me_application_v02/services/location_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

class SolicitarViajeView extends StatelessWidget {
  const SolicitarViajeView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SolicitarViajeViewModel(
        viajeRepository: getIt(),
        tarifaService: getIt(),
        matchingService: getIt(),
        locationService: getIt(),
      ),
      child: const _SolicitarViajeBody(),
    );
  }
}

class _SolicitarViajeBody extends StatefulWidget {
  const _SolicitarViajeBody();

  @override
  State<_SolicitarViajeBody> createState() => _SolicitarViajeBodyState();
}

class _SolicitarViajeBodyState extends State<_SolicitarViajeBody> {
  final MapController _mapController = MapController();
  final _destController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initGPS());
  }

  Future<void> _initGPS() async {
    final locationService = getIt<LocationService>();
    final result = await locationService.getCurrentLocation();
    if (result.isSuccess && mounted) {
      final loc = result.data!;
      final vm = context.read<SolicitarViajeViewModel>();
      await vm.setOrigin(loc);
      _mapController.move(LatLng(loc.latitude, loc.longitude), 15.0);
    }
  }

  @override
  void dispose() {
    _destController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SolicitarViajeViewModel>();
    final authVM = context.watch<AuthViewModel>();
    final user = authVM.currentUsuario;

    final originLatLng = vm.origin != null
        ? LatLng(vm.origin!.latitude, vm.origin!.longitude)
        : null;

    final destLatLng = vm.destination != null
        ? LatLng(vm.destination!.latitude, vm.destination!.longitude)
        : null;

    final routeLatLngs = vm.routePoints
        .map((p) => LatLng(p.latitude, p.longitude))
        .toList();

    return Scaffold(
      body: Stack(
        children: [
          // Mapa
          BaseMapView(
            mapController: _mapController,
            initialCenter: originLatLng ?? const LatLng(AppConstants.ubateCenterLat, AppConstants.ubateCenterLng),
            origin: originLatLng,
            destination: destLatLng,
            routePoints: routeLatLngs,
            onTap: (point) async {
              await vm.onMapTapped(point.latitude, point.longitude);
              if (vm.destination != null) {
                _destController.text = vm.destination!.address;
              }
            },
          ),

          // Botón Atrás
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Material(
                elevation: 4,
                shape: const CircleBorder(),
                color: Colors.white,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black87),
                  onPressed: () => context.pop(),
                ),
              ),
            ),
          ),

          // Panel inferior de solicitud
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Campos de Origen y Destino
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.my_location, color: Colors.blueAccent, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                vm.origin?.address ?? 'Obteniendo origen GPS...',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        Row(
                          children: [
                            const Icon(Icons.location_on, color: Colors.redAccent, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                vm.destination?.address ?? 'Toca el mapa para fijar tu destino',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: vm.destination != null ? FontWeight.w600 : FontWeight.normal,
                                  color: vm.destination != null ? Colors.black87 : Colors.black45,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Selector de Tipo de Vehículo
                  Row(
                    children: [
                      _VehicleTypeOption(
                        label: 'Estándar',
                        icon: Icons.directions_car,
                        isSelected: vm.selectedVehicleType == 'Estándar',
                        onTap: () => vm.setVehicleType('Estándar'),
                      ),
                      const SizedBox(width: 10),
                      _VehicleTypeOption(
                        label: 'Confort',
                        icon: Icons.electric_car,
                        isSelected: vm.selectedVehicleType == 'Confort',
                        onTap: () => vm.setVehicleType('Confort'),
                      ),
                      const SizedBox(width: 10),
                      _VehicleTypeOption(
                        label: 'Van',
                        icon: Icons.airport_shuttle,
                        isSelected: vm.selectedVehicleType == 'Van',
                        onTap: () => vm.setVehicleType('Van'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Estimación de Precio y Distancia
                  if (vm.estimatedTarifa != null) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Tarifa estimada', style: TextStyle(color: Colors.black54, fontSize: 13)),
                            Text(
                              FormatoMoneda.aCop(vm.estimatedTarifa!.precioTotal),
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Chip(
                              avatar: const Icon(Icons.straighten, size: 16, color: Colors.black54),
                              label: Text('${vm.estimatedTarifa!.distanciaKm} km'),
                              backgroundColor: Colors.grey.shade100,
                            ),
                            const SizedBox(width: 6),
                            Chip(
                              avatar: const Icon(Icons.timer_outlined, size: 16, color: Colors.black54),
                              label: Text('${vm.estimatedTarifa!.duracionMinutos} min'),
                              backgroundColor: Colors.grey.shade100,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],

                  if (vm.isError && vm.errorMessage != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        vm.errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  ],

                  // Botón Confirmar Solicitud
                  CustomButton(
                    text: vm.canRequest ? 'Confirmar Solicitud de Viaje' : 'Selecciona un destino',
                    isLoading: vm.isLoading,
                    backgroundColor: vm.canRequest ? Colors.deepPurple : Colors.grey.shade400,
                    onPressed: vm.canRequest
                        ? () async {
                            final rideId = await vm.requestRide(
                              passengerId: user?.uid ?? 'guest',
                              passengerEmail: user?.email ?? '',
                              passengerName: user?.displayName,
                            );
                            if (rideId != null && context.mounted) {
                              context.pushReplacement('/pasajero/buscando/$rideId');
                            }
                          }
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleTypeOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _VehicleTypeOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.deepPurple.shade50 : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? Colors.deepPurple : Colors.transparent,
              width: 1.8,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.deepPurple : Colors.black54, size: 22),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.deepPurple : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
