import 'package:drive_me_application_v02/core/constants/app_constants.dart';
import 'package:drive_me_application_v02/core/di/injector.dart';
import 'package:drive_me_application_v02/core/widgets/base_map_view.dart';
import 'package:drive_me_application_v02/domain/entities/conductor.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:drive_me_application_v02/features/conductor/view/solicitud_entrante_view.dart';
import 'package:drive_me_application_v02/features/conductor/viewmodel/home_conductor_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

class HomeConductorView extends StatelessWidget {
  const HomeConductorView({super.key});

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final user = authVM.currentUsuario;

    return ChangeNotifierProvider(
      create: (_) => HomeConductorViewModel(
        locationService: getIt(),
        usuarioRepository: getIt(),
        viajeRepository: getIt(),
        realtimeService: getIt(),
      )..init(user?.uid ?? ''),
      child: const _HomeConductorBody(),
    );
  }
}

class _HomeConductorBody extends StatefulWidget {
  const _HomeConductorBody();

  @override
  State<_HomeConductorBody> createState() => _HomeConductorBodyState();
}

class _HomeConductorBodyState extends State<_HomeConductorBody> {
  final MapController _mapController = MapController();

  void _recenterMap(LatLng target) {
    _mapController.move(target, 15.5);
  }

  void _showTarifarioModal(BuildContext context) {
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
                      Icon(Icons.request_quote_outlined, color: Colors.amber, size: 28),
                      SizedBox(width: 10),
                      Text(
                        'Tarifario Municipal de Ubaté',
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
                'Tarifas oficiales autorizadas para taxis amarillos en la Villa de San Diego de Ubaté.',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const Divider(height: 24),
              const _TarifaItem(concepto: 'Carrera Mínima Urbana', valor: '\$6.000 COP', nota: 'Perímetro urbano de Ubaté'),
              const SizedBox(height: 10),
              const _TarifaItem(concepto: 'Recargo Nocturno / Festivo', valor: '+\$1.500 COP', nota: '8:00 PM a 6:00 AM y festivos'),
              const SizedBox(height: 10),
              const _TarifaItem(concepto: 'Servicio Puerta a Puerta', valor: '\$7.000 COP', nota: 'Recogida en domicilio'),
              const SizedBox(height: 10),
              const _TarifaItem(concepto: 'Recargo Terminal / Salidas', valor: 'Tarifa normal', nota: 'Sin cobro adicional indebido'),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.amber, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Cumplimiento obligatorio según Decreto 1079 de 2015 del Ministerio de Transporte.',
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

  void _showSoporteVialModal(BuildContext context) {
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
                      Icon(Icons.headset_mic_outlined, color: Colors.deepPurple, size: 28),
                      SizedBox(width: 10),
                      Text(
                        'Soporte y Central de Radio',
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
                'Líneas de asistencia en ruta, central de despacho y emergencias viales en Ubaté.',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const Divider(height: 24),
              _SoporteTile(
                icon: Icons.radio,
                titulo: 'Central de Radio Taxis Ubaté',
                subtitulo: 'Canal de radio y despacho: (601) 855-3000',
                color: Colors.amber.shade800,
              ),
              const SizedBox(height: 10),
              _SoporteTile(
                icon: Icons.local_police,
                titulo: 'Policía de Tránsito y Estación Ubaté',
                subtitulo: 'Línea directa de apoyo policial: 123 / (601) 855-2222',
                color: Colors.blue.shade800,
              ),
              const SizedBox(height: 10),
              _SoporteTile(
                icon: Icons.car_repair,
                titulo: 'Asistencia Mecánica y Grúa',
                subtitulo: 'Servicio de grúa provincia de Ubaté: 310-555-4321',
                color: Colors.orange.shade800,
              ),
              const SizedBox(height: 10),
              _SoporteTile(
                icon: Icons.emergency,
                titulo: 'Ambulancia / Hospital El Salvador',
                subtitulo: 'Urgencias: (601) 855-2000',
                color: Colors.red.shade700,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeVM = context.watch<HomeConductorViewModel>();
    final authVM = context.watch<AuthViewModel>();
    final user = authVM.currentUsuario;
    final Conductor? conductor = user is Conductor ? user : null;
    final String empresaText = (conductor?.empresaTaxi?.isNotEmpty ?? false)
        ? conductor!.empresaTaxi!
        : 'Cootransubaté';
    final String movilText = (conductor?.numeroMovil?.isNotEmpty ?? false)
        ? conductor!.numeroMovil!
        : 'Móvil 012';

    const LatLng ubateCenter = LatLng(AppConstants.ubateCenterLat, AppConstants.ubateCenterLng);
    final LatLng initialCenter = homeVM.currentLocation != null
        ? LatLng(homeVM.currentLocation!.latitude, homeVM.currentLocation!.longitude)
        : ubateCenter;

    final LatLng? driverPosition = homeVM.currentLocation != null
        ? LatLng(homeVM.currentLocation!.latitude, homeVM.currentLocation!.longitude)
        : null;

    return Scaffold(
      body: Stack(
        children: [
          // Mapa en vivo centrado en Ubaté con vehículo
          BaseMapView(
            mapController: _mapController,
            initialCenter: initialCenter,
            driverPosition: driverPosition ?? ubateCenter,
            showRecenterButton: false,
          ),

          // Botón flotante para centrar mapa en ubicación GPS en tiempo real
          Positioned(
            right: 16,
            bottom: homeVM.incomingRequest != null ? 360 : 255,
            child: FloatingActionButton.small(
              heroTag: 'conductor_recenter_fab',
              backgroundColor: Colors.white,
              foregroundColor: Colors.amber.shade900,
              elevation: 4,
              onPressed: () => _recenterMap(driverPosition ?? ubateCenter),
              child: const Icon(Icons.my_location),
            ),
          ),

          // Panel Superior: Estado de Turno Operativo y Vehículo
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Toggle En Turno / Fuera de Turno
                      InkWell(
                        onTap: () => homeVM.toggleOnline(),
                        borderRadius: BorderRadius.circular(24),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: homeVM.isOnline ? Colors.green.shade700 : Colors.grey.shade900,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                homeVM.isOnline ? Icons.check_circle : Icons.power_settings_new,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                homeVM.isOnline ? 'EN TURNO • DISPONIBLE' : 'FUERA DE TURNO',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Botones rápidos: Tarifario, Soporte y Logout
                      Row(
                        children: [
                          Material(
                            shape: const CircleBorder(),
                            color: Colors.white,
                            elevation: 3,
                            child: IconButton(
                              icon: const Icon(Icons.request_quote_outlined, color: Colors.amber, size: 20),
                              tooltip: 'Tarifario Oficial Ubaté',
                              onPressed: () => _showTarifarioModal(context),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Material(
                            shape: const CircleBorder(),
                            color: Colors.white,
                            elevation: 3,
                            child: IconButton(
                              icon: const Icon(Icons.headset_mic_outlined, color: Colors.deepPurple, size: 20),
                              tooltip: 'Soporte y Central de Radio',
                              onPressed: () => _showSoporteVialModal(context),
                            ),
                          ),
                          const SizedBox(width: 6),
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
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Barra de Identificación de Taxi Público Oficial
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade400,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.local_taxi, color: Colors.black87, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Taxi ${conductor?.vehiclePlate ?? 'WDF-123'} • $empresaText • $movilText',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Banner si hay viaje activo asignado
          if (homeVM.hasActiveRide)
            Positioned(
              top: 120,
              left: 16,
              right: 16,
              child: InkWell(
                onTap: () {
                  context.push('/conductor/viaje-activo/${homeVM.activeRide!.id}');
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade700,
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
                      const Icon(Icons.navigation, color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Viaje activo asignado en Ubaté',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              homeVM.activeRide!.status.labelSpanish,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                    ],
                  ),
                ),
              ),
            ),

          // Modal de solicitud entrante
          if (homeVM.incomingRequest != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SolicitudEntranteModal(
                viaje: homeVM.incomingRequest!,
                onAceptar: () async {
                  final rideId = homeVM.incomingRequest!.id;
                  final accepted = await homeVM.aceptarSolicitud(
                    driverEmail: user?.email ?? '',
                    driverName: user?.displayName,
                  );
                  if (accepted && context.mounted) {
                    context.push('/conductor/viaje-activo/$rideId');
                  }
                },
                onRechazar: () => homeVM.rechazarSolicitud(),
              ),
            ),

          // Panel inferior del conductor: Puntos de Acopio y Cockpit
          if (homeVM.incomingRequest == null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Chips de Puntos de Acopio Oficiales en Ubaté
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: UbateLocations.keyPlaces.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (ctx, i) {
                        final place = UbateLocations.keyPlaces[i];
                        return ActionChip(
                          avatar: const Icon(Icons.local_taxi_outlined, size: 16, color: Colors.amber),
                          label: Text(place.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          backgroundColor: Colors.white,
                          elevation: 3,
                          shadowColor: Colors.black26,
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          onPressed: () {
                            _recenterMap(LatLng(place.latitude, place.longitude));
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Cockpit con Accesos directos para Conductor
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.14),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _DriverNavButton(
                          icon: Icons.account_balance_wallet_outlined,
                          label: 'Ganancias',
                          color: Colors.green.shade700,
                          onTap: () => context.push('/conductor/ganancias'),
                        ),
                        _DriverNavButton(
                          icon: Icons.description_outlined,
                          label: 'Documentos',
                          color: Colors.blue.shade700,
                          onTap: () => context.push('/conductor/documentos'),
                        ),
                        _DriverNavButton(
                          icon: Icons.history,
                          label: 'Historial',
                          color: Colors.deepPurple,
                          onTap: () => context.push('/conductor/historial'),
                        ),
                        _DriverNavButton(
                          icon: Icons.person_outline,
                          label: 'Mi Perfil',
                          color: Colors.amber.shade900,
                          onTap: () => context.push('/conductor/perfil'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TarifaItem extends StatelessWidget {
  final String concepto;
  final String valor;
  final String nota;

  const _TarifaItem({
    required this.concepto,
    required this.valor,
    required this.nota,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(concepto, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              Text(nota, style: const TextStyle(color: Colors.black54, fontSize: 11)),
            ],
          ),
        ),
        Text(valor, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.green)),
      ],
    );
  }
}

class _SoporteTile extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final String subtitulo;
  final Color color;

  const _SoporteTile({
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
            backgroundColor: color.withOpacity(0.12),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 2),
                Text(subtitulo, style: const TextStyle(fontSize: 11, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverNavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _DriverNavButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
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
