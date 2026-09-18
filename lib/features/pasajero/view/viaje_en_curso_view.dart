import 'package:drive_me_application_v02/core/di/injector.dart';
import 'package:drive_me_application_v02/core/utils/formato_moneda.dart';
import 'package:drive_me_application_v02/core/widgets/base_map_view.dart';
import 'package:drive_me_application_v02/core/widgets/custom_button.dart';
import 'package:drive_me_application_v02/domain/entities/conductor.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';
import 'package:drive_me_application_v02/features/pasajero/viewmodel/viaje_en_curso_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

class ViajeEnCursoView extends StatelessWidget {
  final String rideId;

  const ViajeEnCursoView({super.key, required this.rideId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ViajeEnCursoViewModel(
        rideId: rideId,
        realtimeService: getIt(),
        viajeRepository: getIt(),
      ),
      child: const _ViajeEnCursoBody(),
    );
  }
}

class _ViajeEnCursoBody extends StatefulWidget {
  const _ViajeEnCursoBody();

  @override
  State<_ViajeEnCursoBody> createState() => _ViajeEnCursoBodyState();
}

class _ViajeEnCursoBodyState extends State<_ViajeEnCursoBody> {
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ViajeEnCursoViewModel>();
    final viaje = vm.viaje;
    final driver = vm.driver;
    final Conductor? conductor = driver is Conductor ? driver : null;

    // Transición automática al finalizar el viaje
    if (vm.isCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.go('/pasajero/resumen/${vm.rideId}');
        }
      });
    }

    if (viaje == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.deepPurple)),
      );
    }

    final originLatLng = LatLng(viaje.origen.latitude, viaje.origen.longitude);
    final destLatLng = LatLng(viaje.destino.latitude, viaje.destino.longitude);
    final driverLatLng = conductor?.currentLat != null && conductor?.currentLng != null
        ? LatLng(conductor!.currentLat!, conductor.currentLng!)
        : null;

    final routeLatLngs = viaje.routePoints
        .map((p) => LatLng(p.latitude, p.longitude))
        .toList();

    return Scaffold(
      body: Stack(
        children: [
          // Mapa en vivo con vehículo en movimiento
          BaseMapView(
            mapController: _mapController,
            initialCenter: driverLatLng ?? originLatLng,
            origin: originLatLng,
            destination: destLatLng,
            driverPosition: driverLatLng,
            routePoints: routeLatLngs,
          ),

          // Estado del viaje flotante y barra piloto
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.navigation, color: Colors.amberAccent, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                viaje.status.labelSpanish,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                viaje.isInProgress
                                    ? 'Hacia: ${viaje.destino.address}'
                                    : 'Conductor en camino a tu recogida',
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Barra de simulación en vivo para pruebas con 1 solo dispositivo
                  if (!viaje.isCompleted && !viaje.isCancelled) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A).withOpacity(0.92),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.amberAccent.withOpacity(0.4)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.flash_on, color: Colors.amberAccent, size: 16),
                          const SizedBox(width: 6),
                          const Expanded(
                            child: Text(
                              'Modo Piloto 1 Disp:',
                              style: TextStyle(
                                color: Colors.amberAccent,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (viaje.isAccepted)
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber,
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () async {
                                final repo = getIt<ViajeRepository>();
                                await repo.actualizarEstadoViaje(
                                  viajeId: viaje.id,
                                  status: RideStatus.onTheWay,
                                );
                              },
                              child: const Text('En camino', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            )
                          else if (viaje.isOnTheWay)
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () async {
                                final repo = getIt<ViajeRepository>();
                                await repo.actualizarEstadoViaje(
                                  viajeId: viaje.id,
                                  status: RideStatus.inProgress,
                                );
                              },
                              child: const Text('Iniciar Viaje', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            )
                          else if (viaje.isInProgress)
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueAccent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () async {
                                final repo = getIt<ViajeRepository>();
                                await repo.actualizarEstadoViaje(
                                  viajeId: viaje.id,
                                  status: RideStatus.completed,
                                );
                              },
                              child: const Text('Finalizar Viaje', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Panel inferior con información del Conductor y Vehículo
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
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
                children: [
                  // Tarjeta PIN de Seguridad (Estilo Uber)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.shade300),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.shield_outlined, color: Colors.amber, size: 22),
                        const SizedBox(width: 8),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PIN de Seguridad',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black87),
                            ),
                            Text(
                              'Díselo al conductor al subir',
                              style: TextStyle(fontSize: 10, color: Colors.black54),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1B4B),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            viaje.codigoVerificacion ?? '1234',
                            style: const TextStyle(
                              color: Colors.amberAccent,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Fila de Conductor
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.amber.shade100,
                        child: const Icon(Icons.person, size: 34, color: Colors.amber),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              viaje.driverName ?? viaje.driverEmail ?? 'Conductor asignado',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  conductor?.rating.toStringAsFixed(1) ?? '5.0',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '• ${conductor?.totalRides ?? 12} viajes',
                                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Tarjeta con Placa y Modelo
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              conductor?.vehiclePlate ?? 'WDF-123',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                letterSpacing: 1,
                              ),
                            ),
                            Text(
                              conductor?.vehicleModel ?? 'Taxi Cootransubaté',
                              style: const TextStyle(fontSize: 11, color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),

                  // Tarifa y botones de contacto + Compartir
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total a pagar', style: TextStyle(color: Colors.black54, fontSize: 12)),
                          Text(
                            FormatoMoneda.aCop(viaje.tarifa.precioTotal),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton.filledTonal(
                            icon: const Icon(Icons.share_outlined),
                            tooltip: 'Compartir detalles con contactos',
                            onPressed: () {
                              final info = '🚖 Viaje en curso con DriveMe:\n'
                                  '• Conductor: ${viaje.driverName ?? "Conductor asignado"}\n'
                                  '• Placa: ${conductor?.vehiclePlate ?? "WDF-123"}\n'
                                  '• Origen: ${viaje.origen.address}\n'
                                  '• Destino: ${viaje.destino.address}\n'
                                  '• PIN de Seguridad: ${viaje.codigoVerificacion ?? "1234"}\n'
                                  '• Estado: ${viaje.status.labelSpanish}';
                              Clipboard.setData(ClipboardData(text: info));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('¡Detalles del viaje copiados! Compártelos con tus contactos.'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 6),
                          IconButton.filledTonal(
                            icon: const Icon(Icons.phone),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Llamando a ${viaje.driverName ?? "conductor"}...')),
                              );
                            },
                          ),
                          const SizedBox(width: 6),
                          IconButton.filledTonal(
                            icon: const Icon(Icons.chat_bubble_outline),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Abriendo chat con el conductor...')),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Botón Cancelar viaje
                  if (!viaje.isInProgress)
                    CustomButton(
                      text: 'Cancelar Viaje',
                      backgroundColor: Colors.red.shade50,
                      textColor: Colors.red.shade700,
                      isLoading: vm.isLoading,
                      onPressed: () async {
                        final cancelled = await vm.cancelarViaje();
                        if (cancelled && context.mounted) {
                          context.go('/pasajero/home');
                        }
                      },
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
