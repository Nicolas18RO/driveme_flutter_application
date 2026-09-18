import 'package:drive_me_application_v02/core/di/injector.dart';
import 'package:drive_me_application_v02/core/widgets/custom_button.dart';
import 'package:drive_me_application_v02/domain/entities/calificacion.dart';
import 'package:drive_me_application_v02/domain/repositories/viaje_repository.dart';
import 'package:drive_me_application_v02/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CalificarViajeView extends StatefulWidget {
  final String rideId;

  const CalificarViajeView({super.key, required this.rideId});

  @override
  State<CalificarViajeView> createState() => _CalificarViajeViewState();
}

class _CalificarViajeViewState extends State<CalificarViajeView> {
  int _estrellas = 5;
  final TextEditingController _comentarioController = TextEditingController();
  final Set<String> _tagsSeleccionados = {};
  bool _enviando = false;

  final List<String> _tagsDisponibles = [
    'Excelente conducción',
    'Vehículo limpio',
    'Puntualidad',
    'Ruta óptima',
    'Trato amable',
    'Manejo seguro en Ubaté',
  ];

  @override
  void dispose() {
    _comentarioController.dispose();
    super.dispose();
  }

  Future<void> _enviarCalificacion() async {
    if (_enviando) return;
    setState(() => _enviando = true);

    final viajeRepo = getIt<ViajeRepository>();
    final comentarioFinal = [
      if (_tagsSeleccionados.isNotEmpty) '[${_tagsSeleccionados.join(', ')}]',
      if (_comentarioController.text.trim().isNotEmpty) _comentarioController.text.trim(),
    ].join(' ');

    final calificacion = Calificacion(
      viajeId: widget.rideId,
      estrellas: _estrellas.toDouble(),
      comentario: comentarioFinal.isEmpty ? 'Excelente servicio' : comentarioFinal,
      fecha: DateTime.now(),
    );

    final result = await viajeRepo.calificarViaje(calificacion);

    if (mounted) {
      setState(() => _enviando = false);
      result.fold(
        (failure) {
          NotificationService().showToast(
            message: 'Error al enviar calificación: ${failure.message}',
            isError: true,
          );
        },
        (_) {
          NotificationService().showToast(
            message: '¡Gracias por calificar tu viaje en DriveMe!',
            isError: false,
          );
          context.go('/pasajero/home');
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Calificar Servicio', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.deepPurple.shade50,
                child: const Icon(Icons.star_rate_rounded, size: 48, color: Colors.amber),
              ),
              const SizedBox(height: 16),
              const Text(
                '¿Cómo estuvo tu experiencia?',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tu retroalimentación ayuda a mejorar la calidad del transporte público en Ubaté.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 24),

              // Selector interactivo de estrellas
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final starValue = index + 1;
                  return IconButton(
                    iconSize: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    icon: Icon(
                      starValue <= _estrellas ? Icons.star_rounded : Icons.star_border_rounded,
                      color: Colors.amber,
                    ),
                    onPressed: () {
                      setState(() => _estrellas = starValue);
                    },
                  );
                }),
              ),
              Text(
                _getStarLabel(_estrellas),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.deepPurple),
              ),
              const SizedBox(height: 28),

              // Etiquetas rápidas de retroalimentación
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Aspectos destacados',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _tagsDisponibles.map((tag) {
                  final isSelected = _tagsSeleccionados.contains(tag);
                  return FilterChip(
                    label: Text(tag, style: TextStyle(fontSize: 12, color: isSelected ? Colors.deepPurple : Colors.black87)),
                    selected: isSelected,
                    selectedColor: Colors.deepPurple.shade100,
                    checkmarkColor: Colors.deepPurple,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _tagsSeleccionados.add(tag);
                        } else {
                          _tagsSeleccionados.remove(tag);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Campo de comentario opcional
              TextField(
                controller: _comentarioController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Escribe un comentario adicional para el conductor (opcional)...',
                  hintStyle: const TextStyle(fontSize: 13),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
              ),
              const SizedBox(height: 32),

              // Botón de Enviar
              CustomButton(
                text: 'Enviar Calificación',
                isLoading: _enviando,
                icon: Icons.check,
                onPressed: _enviarCalificacion,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/pasajero/home'),
                child: const Text('Omitir por ahora', style: TextStyle(color: Colors.black54)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getStarLabel(int stars) {
    switch (stars) {
      case 5:
        return '¡Excelente servicio!';
      case 4:
        return 'Muy buen viaje';
      case 3:
        return 'Servicio regular';
      case 2:
        return 'Mala experiencia';
      case 1:
        return 'Muy deficiente';
      default:
        return '';
    }
  }
}
