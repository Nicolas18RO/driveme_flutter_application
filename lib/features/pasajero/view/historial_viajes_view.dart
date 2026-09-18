import 'package:drive_me_application_v02/core/di/injector.dart';
import 'package:drive_me_application_v02/core/utils/formato_moneda.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:drive_me_application_v02/features/pasajero/viewmodel/historial_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class HistorialViajesView extends StatelessWidget {
  const HistorialViajesView({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().currentUsuario;

    return ChangeNotifierProvider(
      create: (_) => HistorialViewModel(viajeRepository: getIt())
        ..loadHistorialPasajero(user?.uid ?? ''),
      child: const _HistorialViajesBody(),
    );
  }
}

class _HistorialViajesBody extends StatelessWidget {
  const _HistorialViajesBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HistorialViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Mis Viajes', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Builder(
        builder: (context) {
          if (vm.isLoading) {
            return const Center(child: CircularProgressIndicator(color: Colors.deepPurple));
          }

          if (vm.isError && vm.errorMessage != null) {
            return Center(
              child: Text(
                vm.errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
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
                      backgroundColor: Colors.deepPurple.shade50,
                      child: Icon(Icons.local_taxi_outlined, size: 48, color: Colors.deepPurple.shade300),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'No tienes viajes registrados',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Cuando solicites taxis en Ubaté, aquí podrás consultar el detalle, tarifa en COP y calificar tu recorrido.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(200, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => context.go('/pasajero/solicitar-viaje'),
                      icon: const Icon(Icons.add_location_alt_outlined),
                      label: const Text('Solicitar mi primer taxi'),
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
              return _ViajeHistoryCard(viaje: viaje);
            },
          );
        },
      ),
    );
  }
}

class _ViajeHistoryCard extends StatelessWidget {
  final Viaje viaje;

  const _ViajeHistoryCard({required this.viaje});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a', 'es_CO');
    final formattedDate = dateFormat.format(viaje.createdAt);

    Color statusColor = Colors.grey;
    if (viaje.isCompleted) statusColor = Colors.green;
    if (viaje.isCancelled) statusColor = Colors.red;
    if (viaje.isActive) statusColor = Colors.deepPurple;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/pasajero/viaje/${viaje.id}'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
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
                  Text(
                    formattedDate,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      viaje.status.labelSpanish,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.circle, size: 10, color: Colors.green),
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
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 12, color: Colors.redAccent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      viaje.destino.address,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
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
                    '${viaje.tarifa.distanciaKm} km • ${viaje.tarifa.duracionMinutos} min',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  Row(
                    children: [
                      Text(
                        FormatoMoneda.aCop(viaje.tarifa.precioTotal),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right, size: 18, color: Colors.black38),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
