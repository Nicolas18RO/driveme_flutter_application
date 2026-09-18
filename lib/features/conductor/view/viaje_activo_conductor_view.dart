import 'package:drive_me_application_v02/core/di/injector.dart';
import 'package:drive_me_application_v02/core/utils/formato_moneda.dart';
import 'package:drive_me_application_v02/core/widgets/base_map_view.dart';
import 'package:drive_me_application_v02/core/widgets/custom_button.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:drive_me_application_v02/features/conductor/viewmodel/viaje_activo_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

class ViajeActivoConductorView extends StatelessWidget {
  final String rideId;

  const ViajeActivoConductorView({super.key, required this.rideId});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().currentUsuario;

    return ChangeNotifierProvider(
      create: (_) => ViajeActivoViewModel(
        rideId: rideId,
        conductorId: user?.uid ?? '',
        realtimeService: getIt(),
        viajeRepository: getIt(),
        locationService: getIt(),
        usuarioRepository: getIt(),
      ),
      child: const _ViajeActivoConductorBody(),
    );
  }
}

class _ViajeActivoConductorBody extends StatefulWidget {
  const _ViajeActivoConductorBody();

  @override
  State<_ViajeActivoConductorBody> createState() => _ViajeActivoConductorBodyState();
}

class _ViajeActivoConductorBodyState extends State<_ViajeActivoConductorBody> {
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ViajeActivoViewModel>();
    final viaje = vm.viaje;

    if (viaje == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.amber)),
      );
    }

    // Si el viaje se completó, mostrar diálogo o redirigir
    if (vm.isCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 28),
                SizedBox(width: 10),
                Text('¡Viaje Finalizado!'),
              ],
            ),
            content: Text(
              'Has completado el viaje con éxito.\nGanancia: ${FormatoMoneda.aCop(viaje.tarifa.precioTotal)}',
              style: const TextStyle(fontSize: 15),
            ),
            actions: [
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.amber.shade700),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.go('/conductor/home');
                },
                child: const Text('Aceptar', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      });
    }

    final originLatLng = LatLng(viaje.origen.latitude, viaje.origen.longitude);
    final destLatLng = LatLng(viaje.destino.latitude, viaje.destino.longitude);
    final driverLatLng = vm.currentLocation != null
        ? LatLng(vm.currentLocation!.latitude, vm.currentLocation!.longitude)
        : null;

    final routeLatLngs = viaje.routePoints
        .map((p) => LatLng(p.latitude, p.longitude))
        .toList();

    // Configurar texto y color del botón según el estado actual
    String buttonText = 'Iniciar Ruta hacia el Pasajero';
    Color buttonColor = Colors.amber.shade700;
    Color textColor = Colors.black87;

    if (viaje.isOnTheWay) {
      buttonText = 'Pasajero a bordo (Iniciar Viaje)';
      buttonColor = Colors.deepPurple;
      textColor = Colors.white;
    } else if (viaje.isInProgress) {
      buttonText = 'Completar y Cobrar Viaje';
      buttonColor = Colors.green.shade700;
      textColor = Colors.white;
    }

    return Scaffold(
      body: Stack(
        children: [
          // Mapa en vivo de navegación
          BaseMapView(
            mapController: _mapController,
            initialCenter: driverLatLng ?? originLatLng,
            origin: originLatLng,
            destination: destLatLng,
            driverPosition: driverLatLng,
            routePoints: routeLatLngs,
          ),

          // Barra flotante de estado en la parte superior
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2C),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.navigation, color: Colors.amberAccent, size: 24),
                    const SizedBox(width: 12),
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
                                ? 'Destino: ${viaje.destino.address}'
                                : 'Recoger a: ${viaje.origen.address}',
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
            ),
          ),

          // Panel de navegación y control en la parte inferior
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(22),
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
                  // Datos del Pasajero
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.deepPurple.shade100,
                        child: const Icon(Icons.person, color: Colors.deepPurple, size: 30),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              viaje.passengerName ?? viaje.passengerEmail.split('@').first,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              viaje.passengerEmail,
                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        icon: const Icon(Icons.phone),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Llamando a ${viaje.passengerName ?? "pasajero"}...')),
                          );
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  // Tarifa del viaje
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Ganancia del viaje', style: TextStyle(color: Colors.black54, fontSize: 13)),
                      Text(
                        FormatoMoneda.aCop(viaje.tarifa.precioTotal),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Botón de acción principal para avanzar fases
                  CustomButton(
                    text: buttonText,
                    backgroundColor: buttonColor,
                    textColor: textColor,
                    isLoading: vm.isLoading,
                    onPressed: () async {
                      if (viaje.isOnTheWay) {
                        await _mostrarDialogoVerificacionPin(
                          context,
                          vm,
                          viaje.codigoVerificacion,
                        );
                      } else {
                        await vm.avanzarEstado();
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

  Future<void> _mostrarDialogoVerificacionPin(
    BuildContext context,
    ViajeActivoViewModel vm,
    String? codigoEsperado,
  ) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.shield_outlined, color: Colors.amber, size: 28),
              SizedBox(width: 8),
              Text('PIN de Seguridad', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pídele al pasajero su PIN de 4 dígitos para confirmar el inicio del viaje:',
                  style: TextStyle(fontSize: 13, color: Colors.black87),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 8),
                  decoration: InputDecoration(
                    hintText: '0000',
                    counterText: '',
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.amber.shade400),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().length != 4) {
                      return 'Ingresa los 4 dígitos';
                    }
                    if (codigoEsperado != null && val.trim() != codigoEsperado) {
                      return 'PIN incorrecto. Verifica con el pasajero.';
                    }
                    return null;
                  },
                ),
                if (codigoEsperado != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    '(Modo Piloto: PIN del pasajero es $codigoEsperado)',
                    style: const TextStyle(fontSize: 11, color: Colors.black45, fontStyle: FontStyle.italic),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                await vm.avanzarEstado();
              },
              child: const Text('Omitir (Piloto)', style: TextStyle(color: Colors.orange)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.deepPurple),
              onPressed: () async {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(ctx).pop();
                  await vm.avanzarEstado();
                }
              },
              child: const Text('Verificar e Iniciar'),
            ),
          ],
        );
      },
    );
  }
}
