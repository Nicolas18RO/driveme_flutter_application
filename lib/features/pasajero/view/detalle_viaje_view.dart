import 'package:drive_me_application_v02/core/di/injector.dart';
import 'package:drive_me_application_v02/core/utils/formato_moneda.dart';
import 'package:drive_me_application_v02/core/widgets/custom_button.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class DetalleViajeView extends StatelessWidget {
  final String rideId;

  const DetalleViajeView({super.key, required this.rideId});

  @override
  Widget build(BuildContext context) {
    final viajeRepo = getIt<ViajeRepository>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Detalle del Viaje', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: StreamBuilder<Viaje?>(
        stream: viajeRepo.streamViaje(rideId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final viaje = snapshot.data;
          if (viaje == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text('No se encontró el viaje solicitado', style: TextStyle(fontSize: 16, color: Colors.black54)),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('Volver'),
                  ),
                ],
              ),
            );
          }

          final fechaFormateada = DateFormat('dd MMM yyyy • hh:mm a', 'es_CO').format(viaje.createdAt);

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Estado y Fecha
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        fechaFormateada,
                        style: const TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                      _StatusBadge(status: viaje.status),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Tarjeta de Ruta
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.radio_button_checked, size: 18, color: Colors.green),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                viaje.origen.address,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Container(
                            height: 24,
                            width: 2,
                            color: Colors.grey.shade300,
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 18, color: Colors.redAccent),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                viaje.destino.address,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Conductor Asignado
                  if (viaje.driverName != null) ...[
                    const Text('Conductor', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: Colors.amber.shade100,
                            child: const Icon(Icons.person, color: Colors.amber),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  viaje.driverName!,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  viaje.driverEmail ?? 'Conductor verificado',
                                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.star, size: 14, color: Colors.amber),
                                SizedBox(width: 4),
                                Text('5.0', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Desglose de Tarifa
                  const Text('Desglose del Costo (COP)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        _FareRow(label: 'Distancia recorrida', value: '${viaje.tarifa.distanciaKm} km'),
                        const SizedBox(height: 8),
                        _FareRow(label: 'Tiempo estimado', value: '${viaje.tarifa.duracionMinutos} min'),
                        const SizedBox(height: 8),
                        _FareRow(label: 'Tarifa base', value: FormatoMoneda.aCop(viaje.tarifa.tarifaBase)),
                        const SizedBox(height: 8),
                        const _FareRow(label: 'Método de Pago', value: 'Efectivo'),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Pagado', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Acciones
                  if (viaje.status == RideStatus.completed) ...[
                    CustomButton(
                      text: 'Calificar este Viaje',
                      icon: Icons.star_rate_rounded,
                      onPressed: () => context.push('/pasajero/calificar/${viaje.id}'),
                    ),
                    const SizedBox(height: 12),
                  ],
                  CustomButton(
                    text: 'Volver',
                    backgroundColor: Colors.grey.shade100,
                    textColor: Colors.black87,
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final RideStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color text;
    String label;

    switch (status) {
      case RideStatus.completed:
        bg = Colors.green.shade50;
        text = Colors.green.shade800;
        label = 'Completado';
        break;
      case RideStatus.cancelled:
        bg = Colors.red.shade50;
        text = Colors.red.shade800;
        label = 'Cancelado';
        break;
      case RideStatus.inProgress:
        bg = Colors.blue.shade50;
        text = Colors.blue.shade800;
        label = 'En Curso';
        break;
      case RideStatus.accepted:
      case RideStatus.onTheWay:
        bg = Colors.amber.shade50;
        text = Colors.amber.shade900;
        label = 'En Camino';
        break;
      case RideStatus.requested:
        bg = Colors.purple.shade50;
        text = Colors.purple.shade800;
        label = 'Buscando';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Text(
        label,
        style: TextStyle(color: text, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}

class _FareRow extends StatelessWidget {
  final String label;
  final String value;

  const _FareRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.black54, fontSize: 13)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      ],
    );
  }
}
