import 'package:drive_me_application_v02/core/di/injector.dart';
import 'package:drive_me_application_v02/core/utils/formato_moneda.dart';
import 'package:drive_me_application_v02/core/widgets/custom_button.dart';
import 'package:drive_me_application_v02/features/pasajero/viewmodel/viaje_en_curso_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ResumenViajeView extends StatelessWidget {
  final String rideId;

  const ResumenViajeView({super.key, required this.rideId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ViajeEnCursoViewModel(
        rideId: rideId,
        realtimeService: getIt(),
        viajeRepository: getIt(),
      ),
      child: const _ResumenViajeBody(),
    );
  }
}

class _ResumenViajeBody extends StatefulWidget {
  const _ResumenViajeBody();

  @override
  State<_ResumenViajeBody> createState() => _ResumenViajeBodyState();
}

class _ResumenViajeBodyState extends State<_ResumenViajeBody> {
  double _rating = 5.0;
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ViajeEnCursoViewModel>();
    final viaje = vm.viaje;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Resumen del Viaje', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_circle, size: 64, color: Colors.green.shade600),
              ),
              const SizedBox(height: 16),
              const Text(
                '¡Has llegado a tu destino!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Gracias por viajar con DriveMe',
                style: TextStyle(color: Colors.black54, fontSize: 14),
              ),
              const SizedBox(height: 24),

              // Tarjeta de detalles del viaje
              if (viaje != null) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      Text(
                        FormatoMoneda.aCop(viaje.tarifa.precioTotal),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text('Total Pagado', style: TextStyle(color: Colors.black54, fontSize: 13)),
                      const Divider(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatItem(label: 'Distancia', value: '${viaje.tarifa.distanciaKm} km'),
                          _StatItem(label: 'Tiempo', value: '${viaje.tarifa.duracionMinutos} min'),
                          _StatItem(label: 'Vehículo', value: viaje.driverName ?? 'Taxi'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 30),

              // Sección de Calificación
              const Text(
                '¿Cómo fue tu experiencia?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final starValue = index + 1.0;
                  return IconButton(
                    iconSize: 36,
                    icon: Icon(
                      starValue <= _rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                    onPressed: () => setState(() => _rating = starValue),
                  );
                }),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _commentController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Deja un comentario para el conductor (opcional)...',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              CustomButton(
                text: 'Enviar Calificación y Salir',
                isLoading: vm.isLoading,
                backgroundColor: Colors.deepPurple,
                onPressed: () async {
                  await vm.calificarViaje(
                    estrellas: _rating,
                    comentario: _commentController.text.trim(),
                  );
                  if (context.mounted) {
                    context.go('/pasajero/home');
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.black54, fontSize: 12)),
      ],
    );
  }
}
