import 'package:drive_me_application_v02/core/di/injector.dart';
import 'package:drive_me_application_v02/core/utils/formato_moneda.dart';
import 'package:drive_me_application_v02/core/widgets/custom_button.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';
import 'package:drive_me_application_v02/features/pasajero/viewmodel/viaje_en_curso_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class BuscandoConductorView extends StatelessWidget {
  final String rideId;

  const BuscandoConductorView({super.key, required this.rideId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ViajeEnCursoViewModel(
        rideId: rideId,
        realtimeService: getIt(),
        viajeRepository: getIt(),
      ),
      child: const _BuscandoConductorBody(),
    );
  }
}

class _BuscandoConductorBody extends StatefulWidget {
  const _BuscandoConductorBody();

  @override
  State<_BuscandoConductorBody> createState() => _BuscandoConductorBodyState();
}

class _BuscandoConductorBodyState extends State<_BuscandoConductorBody>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ViajeEnCursoViewModel>();
    final viaje = vm.viaje;

    // Redirección reactiva cuando el conductor acepte el viaje
    if (viaje != null && (viaje.isAccepted || viaje.isOnTheWay || viaje.isInProgress)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.go('/pasajero/viaje-en-curso/${vm.rideId}');
        }
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1E1B4B),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Animación Radar
              Center(
                child: SizedBox(
                  width: 220,
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          return Container(
                            width: 220 * _pulseController.value,
                            height: 220 * _pulseController.value,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.amberAccent.withOpacity(1 - _pulseController.value),
                            ),
                          );
                        },
                      ),
                      Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.amber.shade700,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.local_taxi, color: Colors.white, size: 54),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Buscando conductor cercano...',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Estamos contactando a los conductores disponibles más cercanos a tu ubicación',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
              const SizedBox(height: 30),

              // Tarjeta de datos del viaje
              if (viaje != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.my_location, color: Colors.amberAccent, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              viaje.origen.address,
                              style: const TextStyle(color: Colors.white, fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: Colors.redAccent, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              viaje.destino.address,
                              style: const TextStyle(color: Colors.white, fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white24, height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Tarifa estimada:', style: TextStyle(color: Colors.white70, fontSize: 13)),
                          Text(
                            FormatoMoneda.aCop(viaje.tarifa.precioTotal),
                            style: const TextStyle(
                              color: Colors.amberAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),

              // Botón Simular Aceptación (Modo Piloto / 1 Dispositivo)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.flash_on, color: Colors.amberAccent),
                  label: const Text(
                    'Simular Conductor Acepta (Piloto 1 Disp.)',
                    style: TextStyle(
                      color: Colors.amberAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.amberAccent, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: vm.isLoading
                      ? null
                      : () async {
                          final repo = getIt<ViajeRepository>();
                          final res = await repo.simularAceptacionConductorDemo(vm.rideId);
                          if (res.isFailure && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(res.failure?.message ?? 'Error al simular aceptación'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                ),
              ),
              const SizedBox(height: 12),

              // Botón Cancelar Solicitud
              CustomButton(
                text: 'Cancelar Solicitud',
                backgroundColor: Colors.redAccent.shade700,
                textColor: Colors.white,
                isLoading: vm.isLoading,
                onPressed: () async {
                  final cancelled = await vm.cancelarViaje();
                  if (cancelled && context.mounted) {
                    context.go('/pasajero/home');
                  }
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
