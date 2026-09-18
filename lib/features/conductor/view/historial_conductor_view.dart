import 'package:drive_me_application_v02/core/di/injector.dart';
import 'package:drive_me_application_v02/core/utils/formato_moneda.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:drive_me_application_v02/features/pasajero/viewmodel/historial_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class HistorialConductorView extends StatelessWidget {
  const HistorialConductorView({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().currentUsuario;

    return ChangeNotifierProvider(
      create: (_) => HistorialViewModel(viajeRepository: getIt())
        ..loadHistorialConductor(user?.uid ?? ''),
      child: const _HistorialConductorBody(),
    );
  }
}

class _HistorialConductorBody extends StatelessWidget {
  const _HistorialConductorBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HistorialViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Viajes', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Builder(
        builder: (context) {
          if (vm.isLoading) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          if (vm.isError && vm.errorMessage != null) {
            return Center(
              child: Text(vm.errorMessage!, style: const TextStyle(color: Colors.red)),
            );
          }

          if (vm.viajes.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: Colors.amber.shade50,
                      child: Icon(Icons.history_toggle_off_rounded, size: 48, color: Colors.amber.shade700),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Sin carreras completadas',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Conéctate como disponible para recibir solicitudes de pasajeros en la provincia de Ubaté.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.shade700,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(200, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => context.go('/conductor/home'),
                      icon: const Icon(Icons.power_settings_new),
                      label: const Text('Ir al panel de conductor'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: vm.viajes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final viaje = vm.viajes[index];
              return _ConductorRideCard(viaje: viaje);
            },
          );
        },
      ),
    );
  }
}

class _ConductorRideCard extends StatelessWidget {
  final Viaje viaje;

  const _ConductorRideCard({required this.viaje});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');
    final formattedDate = dateFormat.format(viaje.createdAt);

    Color statusColor = Colors.grey;
    if (viaje.isCompleted) statusColor = Colors.green;
    if (viaje.isCancelled) statusColor = Colors.red;
    if (viaje.isActive) statusColor = Colors.amber.shade800;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formattedDate, style: const TextStyle(fontSize: 12, color: Colors.black54)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  viaje.status.labelSpanish,
                  style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const Divider(height: 18),
          Row(
            children: [
              const Icon(Icons.person_pin, size: 16, color: Colors.deepPurple),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pasajero: ${viaje.passengerName ?? viaje.passengerEmail}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.my_location, size: 16, color: Colors.blueAccent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  viaje.origen.address,
                  style: const TextStyle(fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on, size: 16, color: Colors.redAccent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  viaje.destino.address,
                  style: const TextStyle(fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Divider(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${viaje.tarifa.distanciaKm} km',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              Text(
                'Ganancia: ${FormatoMoneda.aCop(viaje.tarifa.precioTotal)}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
