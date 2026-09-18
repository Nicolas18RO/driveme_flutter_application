import 'package:drive_me_application_v02/core/constants/app_constants.dart';
import 'package:drive_me_application_v02/core/di/injector.dart';
import 'package:drive_me_application_v02/core/widgets/base_map_view.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:drive_me_application_v02/features/pasajero/viewmodel/home_pasajero_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

class HomePasajeroView extends StatelessWidget {
  const HomePasajeroView({super.key});

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final user = authVM.currentUsuario;

    return ChangeNotifierProvider(
      create: (_) => HomePasajeroViewModel(
        locationService: getIt(),
        viajeRepository: getIt(),
      )..init(user?.uid ?? ''),
      child: const _HomePasajeroBody(),
    );
  }
}

class _HomePasajeroBody extends StatefulWidget {
  const _HomePasajeroBody();

  @override
  State<_HomePasajeroBody> createState() => _HomePasajeroBodyState();
}

class _HomePasajeroBodyState extends State<_HomePasajeroBody> {
  final MapController _mapController = MapController();

  void _recenterMap(LatLng target) {
    _mapController.move(target, 15.5);
  }

  void _showTarifasModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.local_taxi, color: Colors.amber, size: 28),
                      SizedBox(width: 10),
                      Text(
                        'Tarifas Oficiales Ubaté',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Valores de referencia para el servicio público de taxis en el perímetro urbano de la Villa de San Diego de Ubaté.',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const Divider(height: 24),
              const _TarifaRow(
                concepto: 'Carrera Mínima Urbana',
                descripcion: 'Casco urbano, centro, terminal y zonas comerciales',
                valor: '\$6.000 COP',
                destacado: true,
              ),
              const SizedBox(height: 12),
              const _TarifaRow(
                concepto: 'Recargo Nocturno y Festivo',
                descripcion: 'Aplica de 8:00 PM a 6:00 AM y días festivos',
                valor: '+\$1.500 COP',
              ),
              const SizedBox(height: 12),
              const _TarifaRow(
                concepto: 'Servicio Puerta a Puerta / Terminal',
                descripcion: 'Recogida programada en domicilio o terminal',
                valor: '\$7.000 COP',
              ),
              const SizedBox(height: 12),
              const _TarifaRow(
                concepto: 'Sectores Rurales / Veredas',
                descripcion: 'La Legua, Ventalarga, Guanto, Ojo de Agua',
                valor: 'A convenir',
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.verified, color: Colors.amber, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tarifas vigiladas conforme a disposiciones municipales de transporte público.',
                        style: TextStyle(fontSize: 12, color: Colors.black87),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSeguridadModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.shield_outlined, color: Colors.redAccent, size: 28),
                      SizedBox(width: 10),
                      Text(
                        'Seguridad y Asistencia Ubaté',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Líneas de emergencia y apoyo municipal inmediato activas 24/7 en Ubaté.',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const Divider(height: 24),
              const _SeguridadTile(
                icon: Icons.local_police_outlined,
                titulo: 'Policía Nacional - Estación Ubaté',
                subtitulo: 'Línea 123 • Cuadrante Centro: (601) 855-2222',
                color: Color(0xFF1976D2),
              ),
              const SizedBox(height: 10),
              const _SeguridadTile(
                icon: Icons.local_hospital_outlined,
                titulo: 'Hospital El Salvador de Ubaté',
                subtitulo: 'Urgencias Médicas: (601) 855-2000',
                color: Color(0xFFD32F2F),
              ),
              const SizedBox(height: 10),
              const _SeguridadTile(
                icon: Icons.fire_truck_outlined,
                titulo: 'Cuerpo de Bomberos Ubaté',
                subtitulo: 'Atención de emergencias y rescate: Línea 119',
                color: Colors.deepOrange,
              ),
              const SizedBox(height: 10),
              const _SeguridadTile(
                icon: Icons.support_agent_outlined,
                titulo: 'Soporte y Seguridad DriveMe',
                subtitulo: 'Atención directa para usuarios y monitoreo de viaje',
                color: Colors.deepPurple,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeVM = context.watch<HomePasajeroViewModel>();
    final authVM = context.watch<AuthViewModel>();
    final user = authVM.currentUsuario;

    // Coordenada enfocado en Ubaté por defecto
    const LatLng ubateCenter = LatLng(AppConstants.ubateCenterLat, AppConstants.ubateCenterLng);
    final LatLng initialCenter = homeVM.currentLocation != null
        ? LatLng(homeVM.currentLocation!.latitude, homeVM.currentLocation!.longitude)
        : ubateCenter;

    final LatLng? userPosition = homeVM.currentLocation != null
        ? LatLng(homeVM.currentLocation!.latitude, homeVM.currentLocation!.longitude)
        : null;

    return Scaffold(
      body: Stack(
        children: [
          // Mapa en vivo centrado en Ubaté
          BaseMapView(
            mapController: _mapController,
            initialCenter: initialCenter,
            origin: userPosition ?? ubateCenter,
            showRecenterButton: false,
          ),

          // Botón flotante para centrar mapa en ubicación GPS en tiempo real
          Positioned(
            right: 16,
            bottom: 275,
            child: FloatingActionButton.small(
              heroTag: 'pasajero_recenter_fab',
              backgroundColor: Colors.white,
              foregroundColor: Colors.deepPurple,
              elevation: 4,
              onPressed: () => _recenterMap(userPosition ?? ubateCenter),
              child: const Icon(Icons.my_location),
            ),
          ),

          // Barra superior: Estado municipal, perfil y botones de interés
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  // Badge Municipal y Nombre
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: Colors.deepPurple,
                            backgroundImage: (user?.photoUrl != null && user!.photoUrl!.isNotEmpty)
                                ? NetworkImage(user.photoUrl!)
                                : null,
                            child: (user?.photoUrl == null || user!.photoUrl!.isEmpty)
                                ? const Icon(Icons.person, size: 16, color: Colors.white)
                                : null,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  user?.displayName ?? 'Pasajero',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const Text(
                                  'Villa de San Diego de Ubaté',
                                  style: TextStyle(color: Colors.black54, fontSize: 10),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Botón Tarifas Oficiales
                  Material(
                    shape: const CircleBorder(),
                    color: Colors.white,
                    elevation: 3,
                    child: IconButton(
                      icon: const Icon(Icons.price_change_outlined, color: Colors.amber, size: 22),
                      tooltip: 'Tarifas Oficiales Ubaté',
                      onPressed: () => _showTarifasModal(context),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Botón SOS / Seguridad
                  Material(
                    shape: const CircleBorder(),
                    color: Colors.white,
                    elevation: 3,
                    child: IconButton(
                      icon: const Icon(Icons.shield_outlined, color: Colors.redAccent, size: 22),
                      tooltip: 'Seguridad Ubaté',
                      onPressed: () => _showSeguridadModal(context),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Botón Salir
                  Material(
                    shape: const CircleBorder(),
                    color: Colors.white,
                    elevation: 3,
                    child: IconButton(
                      icon: const Icon(Icons.logout, color: Colors.black87, size: 20),
                      tooltip: 'Cerrar Sesión',
                      onPressed: () async {
                        await authVM.logout();
                        if (context.mounted) context.go('/select-role');
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Banner si hay viaje activo
          if (homeVM.hasActiveRide)
            Positioned(
              top: 80,
              left: 16,
              right: 16,
              child: InkWell(
                onTap: () {
                  final ride = homeVM.activeRide!;
                  if (ride.isRequested) {
                    context.push('/pasajero/buscando/${ride.id}');
                  } else {
                    context.push('/pasajero/viaje-en-curso/${ride.id}');
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.local_taxi, color: Colors.amberAccent, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tienes un viaje en curso en Ubaté',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              homeVM.activeRide!.status.labelSpanish,
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
                    ],
                  ),
                ),
              ),
            ),

          // Tarjeta inferior de Destinos en Ubaté y Acciones
          Positioned(
            left: 16,
            right: 16,
            bottom: 20,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Carrusel de Destinos Frecuentes en Ubaté
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: UbateLocations.keyPlaces.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (ctx, i) {
                      final place = UbateLocations.keyPlaces[i];
                      return ActionChip(
                        avatar: const Icon(Icons.location_on, size: 16, color: Colors.deepPurple),
                        label: Text(place.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        backgroundColor: Colors.white,
                        elevation: 3,
                        shadowColor: Colors.black26,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        onPressed: () {
                          _mapController.move(LatLng(place.latitude, place.longitude), 16.0);
                          context.push('/pasajero/solicitar-viaje');
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),

                // Barra de búsqueda de destino
                InkWell(
                  onTap: () => context.push('/pasajero/solicitar-viaje'),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.14),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search, color: Colors.deepPurple, size: 24),
                        SizedBox(width: 12),
                        Text(
                          '¿A dónde te diriges en Ubaté?',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        Spacer(),
                        Icon(Icons.arrow_forward, color: Colors.black45, size: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Botones de acceso directo
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.local_taxi,
                        label: 'Pedir Taxi',
                        color: Colors.amber.shade800,
                        onTap: () => context.push('/pasajero/solicitar-viaje'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.history,
                        label: 'Mis Viajes',
                        color: Colors.deepPurple,
                        onTap: () => context.push('/pasajero/historial'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.person_outline,
                        label: 'Mi Perfil',
                        color: Colors.teal,
                        onTap: () => context.push('/pasajero/perfil'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TarifaRow extends StatelessWidget {
  final String concepto;
  final String descripcion;
  final String valor;
  final bool destacado;

  const _TarifaRow({
    required this.concepto,
    required this.descripcion,
    required this.valor,
    this.destacado = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                concepto,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: destacado ? Colors.deepPurple : Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                descripcion,
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
        ),
        Text(
          valor,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: destacado ? Colors.amber.shade800 : Colors.black87,
          ),
        ),
      ],
    );
  }
}

class _SeguridadTile extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final String subtitulo;
  final Color color;

  const _SeguridadTile({
    required this.icon,
    required this.titulo,
    required this.subtitulo,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitulo,
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
