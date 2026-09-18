import 'package:drive_me_application_v02/core/di/injector.dart';
import 'package:drive_me_application_v02/core/utils/formato_moneda.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:drive_me_application_v02/features/conductor/viewmodel/ganancias_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ResumenGananciasView extends StatelessWidget {
  const ResumenGananciasView({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().currentUsuario;

    return ChangeNotifierProvider(
      create: (_) => GananciasViewModel(viajeRepository: getIt())
        ..loadGanancias(user?.uid ?? ''),
      child: const _ResumenGananciasBody(),
    );
  }
}

class _ResumenGananciasBody extends StatelessWidget {
  const _ResumenGananciasBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GananciasViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Resumen de Ganancias', style: TextStyle(fontWeight: FontWeight.bold)),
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

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Tarjeta principal de Total Ganado
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.amber.shade700, Colors.amber.shade900],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.shade900.withOpacity(0.3),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ganancias Totales Acumuladas',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      FormatoMoneda.aCop(vm.totalGanancias),
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _StatMini(label: 'Viajes Completados', value: '${vm.totalViajes}'),
                        _StatMini(
                          label: 'Promedio / Viaje',
                          value: FormatoMoneda.aCop(vm.promedioPorViaje),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              const Text(
                'Desglose de Viajes Realizados',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 14),

              if (vm.completedRides.isEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text(
                      'No tienes viajes completados registrados',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                ),
              ] else ...[
                ...vm.completedRides.map((ride) => _GananciaRideTile(viaje: ride)),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _StatMini extends StatelessWidget {
  final String label;
  final String value;

  const _StatMini({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.white70)),
      ],
    );
  }
}

class _GananciaRideTile extends StatelessWidget {
  final Viaje viaje;

  const _GananciaRideTile({required this.viaje});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM, hh:mm a');
    final formattedDate = dateFormat.format(viaje.createdAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formattedDate,
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
                const SizedBox(height: 4),
                Text(
                  viaje.destino.address,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${viaje.tarifa.distanciaKm} km • ${viaje.tarifa.duracionMinutos} min',
                  style: const TextStyle(fontSize: 11, color: Colors.black45),
                ),
              ],
            ),
          ),
          Text(
            '+ ${FormatoMoneda.aCop(viaje.tarifa.precioTotal)}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.green.shade700,
            ),
          ),
        ],
      ),
    );
  }
}
