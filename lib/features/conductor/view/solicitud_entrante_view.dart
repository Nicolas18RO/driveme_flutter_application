import 'dart:async';
import 'package:drive_me_application_v02/core/constants/app_constants.dart';
import 'package:drive_me_application_v02/core/utils/formato_moneda.dart';
import 'package:drive_me_application_v02/core/widgets/custom_button.dart';
import 'package:drive_me_application_v02/domain/entities/viaje.dart';
import 'package:flutter/material.dart';

class SolicitudEntranteModal extends StatefulWidget {
  final Viaje viaje;
  final VoidCallback onAceptar;
  final VoidCallback onRechazar;

  const SolicitudEntranteModal({
    super.key,
    required this.viaje,
    required this.onAceptar,
    required this.onRechazar,
  });

  @override
  State<SolicitudEntranteModal> createState() => _SolicitudEntranteModalState();
}

class _SolicitudEntranteModalState extends State<SolicitudEntranteModal> {
  late int _remainingSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = AppConstants.requestTimeoutSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds > 1) {
        setState(() => _remainingSeconds--);
      } else {
        _timer?.cancel();
        widget.onRechazar();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viaje = widget.viaje;
    final progress = _remainingSeconds / AppConstants.requestTimeoutSeconds;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(26),
          topRight: Radius.circular(26),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 20,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Barra de progreso del temporizador
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                _remainingSeconds > 5 ? Colors.amber.shade700 : Colors.redAccent,
              ),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'NUEVA SOLICITUD DE VIAJE',
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                '$_remainingSeconds s',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Ganancia y distancia
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ganancia estimada', style: TextStyle(color: Colors.black54, fontSize: 13)),
                  Text(
                    FormatoMoneda.aCop(viaje.tarifa.precioTotal),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${viaje.tarifa.distanciaKm} km',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '~${viaje.tarifa.duracionMinutos} min',
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 24),

          // Direcciones Origen y Destino
          Row(
            children: [
              const Icon(Icons.my_location, color: Colors.blueAccent, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  viaje.origen.address,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.redAccent, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  viaje.destino.address,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Botones Aceptar / Rechazar
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onRechazar,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: Colors.black26),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Rechazar',
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: CustomButton(
                  text: 'Aceptar Viaje',
                  backgroundColor: Colors.amber.shade700,
                  textColor: Colors.black87,
                  onPressed: widget.onAceptar,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
