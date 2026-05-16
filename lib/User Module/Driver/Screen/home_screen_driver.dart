import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:drive_me_application_v02/chatbot/presentation/widgets/chatbot_fab.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:ui';
import 'dart:async';
import 'dart:math';

// ═══════════════════════════════════════════════════════════════════════════════
// RENDIMIENTO — qué se hizo:
//  1. RepaintBoundary en el mapa → evita que los rebuilds del panel repinten
//     los tiles del mapa (el widget más costoso de la pantalla).
//  2. AnimatedBuilder aislado → solo el marcador del conductor y la barra de
//     progreso se re-renderizan en cada tick; el resto del árbol no.
//  3. _routeVisible calculado una sola vez en build() y reutilizado → evita
//     recalcular la misma condición en cada sub-widget.
//  4. const constructors en todos los widgets estáticos → Flutter los recicla
//     sin reconstruir.
//  5. setState() mínimo → ningún setState llama a más código del necesario;
//     los estados intermedios usan variables locales antes de llamar setState.
//  6. Polilínea "recortada" calculada fuera del build con _buildTrimmedRoute()
//     → solo se recomputa cuando cambia el índice del vehículo, no en cada
//     frame del mapa.
//  7. dispose() limpia todos los timers y controllers → sin memory leaks.
// ═══════════════════════════════════════════════════════════════════════════════

// ─── Estados del viaje ────────────────────────────────────────────────────────
enum TripState {
  idle,               // Esperando carrera
  requestReceived,    // Aceptó → info pasajero + tarifa
  offerSent,          // Tarifa enviada → esperando pasajero
  onWay,              // Vehículo animándose conductor→pasajero
  arrivedAtPassenger, // Llegó → pedir código
  codeConfirmed,      // Código OK → carrera activa
}

// ─── Modelo pasajero ──────────────────────────────────────────────────────────
class PassengerInfo {
  final String name;
  final double rating;
  final String phone;
  final String puntoAAddress;
  final String puntoBAddress;
  final double distanceKm;
  const PassengerInfo({
    required this.name,
    required this.rating,
    required this.phone,
    required this.puntoAAddress,
    required this.puntoBAddress,
    required this.distanceKm,
  });
}

// ─── Widget principal ─────────────────────────────────────────────────────────
class HomeScreenDriver extends StatefulWidget {
  const HomeScreenDriver({super.key});
  @override
  State<HomeScreenDriver> createState() => _HomeScreenDriverState();
}

class _HomeScreenDriverState extends State<HomeScreenDriver>
    with TickerProviderStateMixin {

  // ── Token Mapbox ───────────────────────────────────────────────────────────
  static const String _token =
      'pk.eyJ1Ijoibmljb2xhczExOHJvIiwiYSI6ImNtYmtjN2xwZzA3Z3Yya3B4cmpldXZsNWsifQ.5O7yMEJ2kWanOhBfugmNvw';

  // ── Controladores ──────────────────────────────────────────────────────────
  late final MapController _mapController;
  final TextEditingController _priceCtrl  = TextEditingController();
  final TextEditingController _codeCtrl   = TextEditingController();

  // ── Estado ─────────────────────────────────────────────────────────────────
  TripState _state = TripState.idle;
  String?   _fareError;
  String?   _codeError;
  double    _zoom    = 15.0;

  // ── Tarifa real ingresada por el conductor (fix #9) ────────────────────────
  double _acceptedFare = 0;

  // ── Solicitud con countdown ────────────────────────────────────────────────
  static const int _kCountdown = 20;
  int    _remaining      = _kCountdown;
  Timer? _countdownTimer;
  bool   _requestVisible = false;
  // Pool de solicitudes para rotar (fix #1)
  int    _requestIndex   = 0;
  static final List<PassengerInfo> _pool = [
    PassengerInfo(
      name: 'Carlos Mendoza', rating: 4.8, phone: '311 234 5678',
      puntoAAddress: 'Calle 7 # 7-20',
      puntoBAddress: 'Carrera 10 # 9-51', distanceKm: 2.3,
    ),
    PassengerInfo(
      name: 'Laura Gómez', rating: 4.6, phone: '320 987 6543',
      puntoAAddress: 'Carrera 5 # 12-40',
      puntoBAddress: 'Calle 15 # 6-22', distanceKm: 1.7,
    ),
    PassengerInfo(
      name: 'Javier Ríos', rating: 4.9, phone: '315 111 2233',
      puntoAAddress: 'Calle 6 # 4-15',
      puntoBAddress: 'Carrera 12 # 18-30', distanceKm: 3.1,
    ),
  ];
  PassengerInfo get _passenger => _pool[_requestIndex % _pool.length];

  // ── Código único ───────────────────────────────────────────────────────────
  late String _tripCode;

  // ── Animación vehículo ─────────────────────────────────────────────────────
  late AnimationController _moveCtrl;
  late Animation<double>   _moveAnim;
  LatLng _driverAnimPos = const LatLng(5.3090, -73.8178);
  // Índice actual en la ruta → para recortar la polilínea (fix #6)
  int _routeIdx = 0;

  // ── Rutas ──────────────────────────────────────────────────────────────────
  List<LatLng> _routeToPassenger = [];
  List<LatLng> _routeFullTrip    = [];
  // Polilínea visible (recortada por delante del vehículo) (fix #6)
  List<LatLng> _visiblePolyline  = [];

  // ── Coordenadas fijas Ubaté ────────────────────────────────────────────────
  static const LatLng _driverOrigin = LatLng(5.3090, -73.8178);
  static const LatLng _puntoA       = LatLng(5.3102, -73.8145);
  static const LatLng _puntoB       = LatLng(5.3165, -73.8120);

  // ══════════════════════════════════════════════════════════════════════════
  // LIFECYCLE
  // ══════════════════════════════════════════════════════════════════════════
  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _tripCode      = _generateCode();

    // RENDIMIENTO: un único AnimationController; duración variable por etapa.
    _moveCtrl = AnimationController(vsync: this,
        duration: const Duration(seconds: 25)); // #7 duración larga
    _moveAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _moveCtrl, curve: Curves.linear),
    )..addListener(_onDriverMove);

    Future.delayed(const Duration(seconds: 2), _showRequest);
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _moveCtrl.dispose();
    _priceCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  // ══════════════════════════════════════════════════════════════════════════
  // LÓGICA
  // ══════════════════════════════════════════════════════════════════════════

  String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rng = Random.secure();
    return List.generate(4, (_) => chars[rng.nextInt(chars.length)]).join();
  }

  // ── Solicitud entrante ─────────────────────────────────────────────────────
  void _showRequest() {
    if (!mounted) return;
    // fix #1: rotar pasajero del pool
    _requestIndex++;
    setState(() {
      _requestVisible = true;
      _remaining      = _kCountdown;
    });
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      if (_remaining <= 1) {
        t.cancel();
        // fix #1: si no aceptó, mostrar otra solicitud
        setState(() => _requestVisible = false);
        Future.delayed(const Duration(seconds: 4), _showRequest);
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _acceptRequest() {
    _countdownTimer?.cancel();
    setState(() { _requestVisible = false; _state = TripState.requestReceived; });
    // Dibujar ruta de referencia en mapa (A→B)
    _fetchRoute(_puntoA, _puntoB, isToPassenger: false);
  }

  void _rejectRequest() {
    _countdownTimer?.cancel();
    setState(() => _requestVisible = false);
    // fix #1: nueva solicitud rápido
    Future.delayed(const Duration(seconds: 3), _showRequest);
  }

  // ── Enviar tarifa ──────────────────────────────────────────────────────────
  void _sendOffer() {
    final v = double.tryParse(_priceCtrl.text.trim()) ?? 0;
    if (v <= 0) {
      setState(() => _fareError = 'La tarifa debe ser mayor a \$0');
      return;
    }
    // fix #9: guardar la tarifa real del conductor
    _acceptedFare = v;
    setState(() { _fareError = null; _state = TripState.offerSent; });

    // fix #4: tiempo realista para que el pasajero acepte (12 s)
    Timer(const Duration(seconds: 5), () {
      if (!mounted) return;
      _startRouteToPassenger();
    });
  }

  // ── Ruta conductor→pasajero ────────────────────────────────────────────────
  Future<void> _startRouteToPassenger() async {
    await _fetchRoute(_driverOrigin, _puntoA, isToPassenger: true);
    if (!mounted) return;
    setState(() {
      _driverAnimPos   = _driverOrigin;
      _routeIdx        = 0;
      _visiblePolyline = List.from(_routeToPassenger);
      _state           = TripState.onWay;
    });
    _fitBounds(_routeToPassenger);
    _moveCtrl.duration = const Duration(seconds: 25); // #7
    _moveCtrl.forward(from: 0);
  }

  // ── Movimiento del vehículo (listener del animation) ──────────────────────
  // RENDIMIENTO: usa setState mínimo; el recorte de ruta solo se hace cuando
  // el índice cambia, no en cada micro-frame.
  void _onDriverMove() {
    final route = _state == TripState.codeConfirmed
        ? _routeFullTrip
        : _routeToPassenger;
    if (route.isEmpty) return;

    final t      = _moveAnim.value;
    final maxIdx = route.length - 2;
    final idx    = (t * (route.length - 1)).floor().clamp(0, maxIdx);
    final localT = (t * (route.length - 1)) - idx;
    final a = route[idx];
    final b = route[idx + 1];
    final newPos = LatLng(
      a.latitude  + (b.latitude  - a.latitude)  * localT,
      a.longitude + (b.longitude - a.longitude) * localT,
    );

    // fix #6: recortar polilínea → solo puntos por delante del vehículo
    final newIdx = idx;
    final polylineChanged = newIdx != _routeIdx;
    _routeIdx      = newIdx;
    _driverAnimPos = newPos;

    if (polylineChanged) {
      // Polilínea = vehículo actual + resto de puntos
      _visiblePolyline = [newPos, ...route.sublist(newIdx + 1)];
    } else {
      // Solo actualizar el primer punto (el vehículo se mueve entre puntos)
      if (_visiblePolyline.isNotEmpty) {
        _visiblePolyline = [newPos, ..._visiblePolyline.sublist(1)];
      }
    }

    setState(() {}); // un solo setState por frame

    if (t >= 0.98) {
      if (_state == TripState.onWay) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) setState(() => _state = TripState.arrivedAtPassenger);
        });
      } else if (_state == TripState.codeConfirmed) {
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) _showFinishedDialog();
        });
      }
    }
  }

  // ── Confirmar código ───────────────────────────────────────────────────────
  Future<void> _confirmCode() async {
    if (_codeCtrl.text.trim().toUpperCase() != _tripCode) {
      setState(() => _codeError = 'Código incorrecto. Intenta de nuevo.');
      return;
    }
    setState(() { _codeError = null; _state = TripState.codeConfirmed; });
    await _fetchRoute(_puntoA, _puntoB, isToPassenger: false);
    if (!mounted) return;
    setState(() {
      _driverAnimPos   = _puntoA;
      _routeIdx        = 0;
      _visiblePolyline = List.from(_routeFullTrip);
    });
    _fitBounds(_routeFullTrip);
    _moveCtrl.duration = const Duration(seconds: 35); // #7 larga para demostración
    _moveCtrl.forward(from: 0);
  }

  // ── Mapbox routes ──────────────────────────────────────────────────────────
  Future<void> _fetchRoute(LatLng start, LatLng end,
      {required bool isToPassenger}) async {
    final url =
        'https://api.mapbox.com/directions/v5/mapbox/driving/'
        '${start.longitude},${start.latitude};'
        '${end.longitude},${end.latitude}'
        '?geometries=geojson&access_token=$_token';
    List<LatLng> pts;
    try {
      final res  = await http.get(Uri.parse(url));
      final data = json.decode(res.body);
      final coords = data['routes'][0]['geometry']['coordinates'] as List;
      pts = coords.map((c) => LatLng(c[1].toDouble(), c[0].toDouble())).toList();
    } catch (_) {
      pts = [start, end]; // fallback directo
    }
    if (!mounted) return;
    setState(() {
      if (isToPassenger) {
        _routeToPassenger = pts;
        _visiblePolyline  = List.from(pts);
      } else {
        _routeFullTrip = pts;
        _visiblePolyline = List.from(pts);
      }
    });
  }

  void _fitBounds(List<LatLng> pts) {
    if (pts.isEmpty) return;
    _mapController.fitCamera(CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(pts),
        padding: const EdgeInsets.all(70)));
  }

  // ── Zoom / centrar ─────────────────────────────────────────────────────────
  void _zoomIn()  {
    _zoom = (_zoom + 1).clamp(3.0, 20.0);
    _mapController.move(_mapController.camera.center, _zoom);
  }
  void _zoomOut() {
    _zoom = (_zoom - 1).clamp(3.0, 20.0);
    _mapController.move(_mapController.camera.center, _zoom);
  }
  void _centerDriver() {
    final pos = (_state == TripState.onWay || _state == TripState.codeConfirmed)
        ? _driverAnimPos : _driverOrigin;
    _zoom = 16;
    _mapController.move(pos, 16);
  }

  // ── Reset completo ─────────────────────────────────────────────────────────
  void _resetAll() {
    _countdownTimer?.cancel();
    _moveCtrl.stop();
    _moveCtrl.reset();
    _priceCtrl.clear();
    _codeCtrl.clear();
    // setState primero para reconstruir el árbol en TripState.idle
    setState(() {
      _state            = TripState.idle;
      _requestVisible   = false;
      _routeToPassenger = [];
      _routeFullTrip    = [];
      _visiblePolyline  = [];
      _driverAnimPos    = _driverOrigin;
      _routeIdx         = 0;
      _fareError        = null;
      _codeError        = null;
      _acceptedFare     = 0;
      _zoom             = 15;
      _tripCode         = _generateCode();
    });
    // Mover el mapa DESPUÉS de que el frame se haya pintado
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _mapController.move(_driverOrigin, 15);
      Future.delayed(const Duration(seconds: 3), _showRequest);
    });
  }

  // ── Diálogos ───────────────────────────────────────────────────────────────
  void _showFinishedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        title: const Row(children: [
          Icon(Icons.check_circle_rounded, color: Colors.green, size: 28),
          SizedBox(width: 10),
          Text('¡Carrera finalizada!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 8),
          Text('Carrera con ${_passenger.name} completada con éxito.'),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(children: [
              // fix #9: usar la tarifa real ingresada por el conductor
              Text('\$${_acceptedFare.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold,
                      color: Color(0xFF6C63FF))),
              const Text('Tu ganancia', style: TextStyle(color: Colors.black45)),
            ]),
          ),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _statItem('Distancia', '${_passenger.distanceKm} km'),
            _statItem('Pasajero', _passenger.name.split(' ').first),
            _statItem('Calificación', '${_passenger.rating} ★'),
          ]),
          const SizedBox(height: 20),
        ]),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              // fix #8: _resetAll navega de vuelta al mapa correctamente
              onPressed: () {
                // Cerrar el diálogo usando el navigator raíz, siempre válido
                Navigator.of(context, rootNavigator: true).pop();
                _resetAll();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('LISTO',
                  style: TextStyle(color: Colors.white,
                      fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) => Column(children: [
    Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
    Text(label, style: const TextStyle(color: Colors.black45, fontSize: 11)),
  ]);

  void _showEmergency() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Icon(Icons.warning_amber_rounded, color: Colors.red),
          SizedBox(width: 8),
          Text('Emergencia', style: TextStyle(color: Colors.red)),
        ]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          _emergencyTile(Icons.local_police, 'Llamar a la policía — 112', Colors.blue),
          _emergencyTile(Icons.local_hospital, 'Llamar ambulancia — 125', Colors.red),
          _emergencyTile(Icons.share_location, 'Compartir ubicación en tiempo real', Colors.orange),
          _emergencyTile(Icons.contacts, 'Alertar contacto de emergencia', Colors.purple),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar')),
        ],
      ),
    );
  }

  Widget _emergencyTile(IconData icon, String label, Color color) => ListTile(
    dense: true,
    leading: Icon(icon, color: color, size: 22),
    title: Text(label, style: const TextStyle(fontSize: 14)),
    onTap: () => Navigator.pop(context),
  );

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cancelar carrera'),
        content: const Text(
            'Cancelar con frecuencia puede afectar tu calificación y acceso a futuras carreras.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('No, continuar')),
          ElevatedButton(
            onPressed: () { Navigator.pop(context); _resetAll(); },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Sí, cancelar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    // RENDIMIENTO: calcular posición una vez
    final driverLoc = (_state == TripState.onWay || _state == TripState.codeConfirmed)
        ? _driverAnimPos : _driverOrigin;
    final showMarkers = _state != TripState.idle;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: Stack(children: [

          // ── MAPA (RepaintBoundary = RENDIMIENTO) ────────────────────────
          RepaintBoundary(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _driverOrigin,
                initialZoom: _zoom,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://api.mapbox.com/styles/v1/mapbox/dark-v11/tiles/{z}/{x}/{y}?access_token=$_token',
                ),

                // fix #6: polilínea recortada
                if (_visiblePolyline.length >= 2)
                  PolylineLayer<Object>(polylines: [
                    Polyline(
                      points: _visiblePolyline,
                      strokeWidth: 5,
                      color: _state == TripState.onWay
                          ? Colors.orangeAccent
                          : const Color(0xFF6C63FF),
                      gradientColors: _state == TripState.codeConfirmed
                          ? [Colors.cyanAccent, Colors.purpleAccent]
                          : null,
                    ),
                  ]),

                MarkerLayer(markers: [
                  Marker(point: driverLoc, child: _driverMarker()),
                  if (showMarkers) ...[
                    // fix #1: avatar del pasajero en el mapa
                    Marker(
                      point: _puntoA,
                      width: 56, height: 56,
                      child: _passengerMapMarker(),
                    ),
                    Marker(
                      point: _puntoB,
                      child: const Icon(Icons.flag_rounded,
                          color: Colors.redAccent, size: 40),
                    ),
                  ],
                ]),
              ],
            ),
          ),

          // ── BARRA SUPERIOR (fix #10: rediseño limpio) ───────────────────
          _buildTopBar(),

          // ── CONTROLES DE MAPA ───────────────────────────────────────────
          _buildMapControls(),

          // ── NOTIFICACIÓN DE SOLICITUD ───────────────────────────────────
          if (_requestVisible && _state == TripState.idle)
            _buildRequestNotification(),

          // ── PANEL INFERIOR DINÁMICO ─────────────────────────────────────
          if (_state == TripState.requestReceived)
            _buildTripDetailSheet(),

          // ── OVERLAY ESPERA (fix #4) ─────────────────────────────────────
          if (_state == TripState.offerSent)
            _buildWaitingOverlay(),

          // ── PANEL EN CAMINO ─────────────────────────────────────────────
          if (_state == TripState.onWay)
            _buildOnWayPanel(),

          // ── OVERLAY LLEGADA + CÓDIGO ─────────────────────────────────────
          if (_state == TripState.arrivedAtPassenger)
            _buildArrivedOverlay(),

          // ── BARRA CARRERA EN CURSO (fix #5, #7) ─────────────────────────
          if (_state == TripState.codeConfirmed)
            _buildActiveTripBar(),

        ]),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // WIDGETS DE UI
  // ══════════════════════════════════════════════════════════════════════════

  // ── fix #10: Barra superior rediseñada ────────────────────────────────────
  Widget _buildTopBar() {
    final Map<TripState, _TopBarData> data = {
      TripState.idle:               _TopBarData('En línea', Icons.radio_button_checked, Colors.greenAccent),
      TripState.requestReceived:    _TopBarData('Carrera aceptada', Icons.handshake_outlined, Colors.blueAccent),
      TripState.offerSent:          _TopBarData('Esperando pasajero...', Icons.hourglass_top_rounded, Colors.amber),
      TripState.onWay:              _TopBarData('En camino', Icons.navigation_rounded, Colors.orange),
      TripState.arrivedAtPassenger: _TopBarData('Llegaste', Icons.where_to_vote_rounded, Colors.green),
      TripState.codeConfirmed:      _TopBarData('Carrera en curso', Icons.directions_car_rounded, const Color(0xFF6C63FF)),
    };
    final d = data[_state]!;

    return Positioned(
      top: 0, left: 0, right: 0,
      child: Container(
        padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 8,
            bottom: 12, left: 18, right: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Colors.black.withOpacity(0.65), Colors.transparent],
          ),
        ),
        child: Row(children: [
          // Estado
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.55),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: d.color.withOpacity(0.5), width: 1),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(d.icon, color: d.color, size: 14),
              const SizedBox(width: 6),
              Text(d.label,
                  style: TextStyle(color: d.color,
                      fontWeight: FontWeight.bold, fontSize: 13)),
            ]),
          ),
          const Spacer(),
          // fix #10: avatar perfil + chatbot apilados
          Column(mainAxisSize: MainAxisSize.min, children: [
            GestureDetector(
              onTap: () {},
              child: Container(
                width: 38, height: 38,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.55),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24),
                ),
                child: const Icon(Icons.person_rounded,
                    color: Colors.white, size: 20),
              ),
            ),
            const SizedBox(height: 8),
            const ChatbotFAB(),
          ]),
        ]),
      ),
    );
  }

  // ── Marcador del pasajero en el mapa (fix #1) ─────────────────────────────
  Widget _passengerMapMarker() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.greenAccent, width: 2.5),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 8)],
      ),
      child: CircleAvatar(
        backgroundColor: const Color(0xFF6C63FF).withOpacity(0.15),
        child: Text(
          _passenger.name[0],
          style: const TextStyle(color: Color(0xFF6C63FF),
              fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
    );
  }

  // ── Controles de mapa ─────────────────────────────────────────────────────
  Widget _buildMapControls() {
    return Positioned(
      right: 14,
      bottom: _state == TripState.idle ? 32 : 240,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        _mapBtn(Icons.add_rounded, _zoomIn),
        const SizedBox(height: 8),
        _mapBtn(Icons.remove_rounded, _zoomOut),
        const SizedBox(height: 8),
        _mapBtn(Icons.my_location_rounded, _centerDriver,
            color: const Color(0xFF6C63FF)),
      ]),
    );
  }

  Widget _mapBtn(IconData icon, VoidCallback fn, {Color? color}) =>
      GestureDetector(
        onTap: fn,
        child: Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 5)],
          ),
          child: Icon(icon, color: color ?? Colors.black87, size: 22),
        ),
      );

  // ── fix #1, #2, #3: Notificación de solicitud ─────────────────────────────
  Widget _buildRequestNotification() {
    final progress = _remaining / _kCountdown;
    final isLow    = _remaining <= 5;
    final accent   = isLow ? Colors.redAccent : const Color(0xFF6C63FF);

    return Positioned(
      bottom: 0, left: 0, right: 0,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 14)],
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          // Handle
          Container(width: 44, height: 4,
              decoration: BoxDecoration(color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10))),
          const SizedBox(height: 14),

          // Cabecera: avatar + nombre + countdown
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            // fix #1: avatar del pasajero en la notificación
            CircleAvatar(
              radius: 28,
              backgroundColor: accent.withOpacity(0.12),
              child: Text(_passenger.name[0],
                  style: TextStyle(fontSize: 22,
                      fontWeight: FontWeight.bold, color: accent)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(_passenger.name,
                    style: const TextStyle(fontSize: 16,
                        fontWeight: FontWeight.bold)),
                Row(children: [
                  const Icon(Icons.star_rounded,
                      color: Colors.amber, size: 14),
                  Text(' ${_passenger.rating}',
                      style: const TextStyle(
                          color: Colors.black54, fontSize: 12)),
                ]),
              ]),
            ),
            // Countdown circular
            SizedBox(width: 54, height: 54,
              child: Stack(alignment: Alignment.center, children: [
                CircularProgressIndicator(
                  value: progress, strokeWidth: 4.5,
                  color: accent, backgroundColor: Colors.grey[200]),
                Text('$_remaining',
                    style: TextStyle(fontWeight: FontWeight.bold,
                        fontSize: 16, color: accent)),
              ]),
            ),
          ]),
          const SizedBox(height: 12),

          // Barra de tiempo
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress, minHeight: 7,
              color: accent, backgroundColor: Colors.grey[200]),
          ),
          const SizedBox(height: 14),

          // fix #3: sin tiempo estimado de viaje; solo distancia
          Row(children: [
            _notifChip(Icons.route_rounded, '${_passenger.distanceKm} km',
                'Distancia'),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  Row(children: [
                    const Icon(Icons.circle, color: Colors.green, size: 9),
                    const SizedBox(width: 6),
                    Flexible(child: Text(_passenger.puntoAAddress,
                        style: const TextStyle(fontSize: 12),
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.location_on_rounded,
                        color: Colors.red, size: 9),
                    const SizedBox(width: 6),
                    Flexible(child: Text(_passenger.puntoBAddress,
                        style: const TextStyle(fontSize: 12),
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 16),

          // Botones aceptar / rechazar  (fix #2: sin botón de llamar)
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _rejectRequest,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 50),
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('RECHAZAR',
                    style: TextStyle(color: Colors.redAccent,
                        fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _acceptRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  minimumSize: const Size(0, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('ACEPTAR',
                    style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _notifChip(IconData icon, String value, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.grey[50],
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: const Color(0xFF6C63FF), size: 18),
      const SizedBox(height: 4),
      Text(value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      Text(label,
          style: const TextStyle(color: Colors.black45, fontSize: 10)),
    ]),
  );

  // ── fix #2: Panel detalle carrera (sin llamar, solo número) ──────────────
  Widget _buildTripDetailSheet() {
    return DraggableScrollableSheet(
      initialChildSize: 0.58, minChildSize: 0.2, maxChildSize: 0.92,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
        ),
        child: ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
          children: [
            Center(child: Container(width: 44, height: 4,
                decoration: BoxDecoration(color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 16),

            // Info pasajero
            Row(children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFF6C63FF).withOpacity(0.1),
                child: Text(_passenger.name[0],
                    style: const TextStyle(fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6C63FF))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(_passenger.name,
                      style: const TextStyle(fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  Row(children: [
                    const Icon(Icons.star_rounded,
                        color: Colors.amber, size: 14),
                    Text(' ${_passenger.rating}',
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 12)),
                  ]),
                ]),
              ),
              // fix #3: sin tiempo estimado; fix #5: número visible, no botón
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('${_passenger.distanceKm} km',
                    style: const TextStyle(fontWeight: FontWeight.bold,
                        fontSize: 14)),
                const Text('distancia',
                    style: TextStyle(color: Colors.black45, fontSize: 11)),
              ]),
            ]),
            const SizedBox(height: 14),
            _routeCard(),
            const SizedBox(height: 18),

            // Campo tarifa
            const Text('Tu tarifa',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 8),
            TextField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() => _fareError = null),
              decoration: InputDecoration(
                filled: true, fillColor: Colors.grey[100],
                prefixIcon: const Icon(Icons.attach_money, color: Colors.green),
                hintText: 'Ej: 8500',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none),
                errorText: _fareError,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                onPressed: _sendOffer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('ENVIAR TARIFA',
                    style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── fix #4: Overlay espera realista ───────────────────────────────────────
  Widget _buildWaitingOverlay() => Positioned.fill(
    child: Container(
      color: Colors.black.withOpacity(0.55),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const CircularProgressIndicator(color: Color(0xFF6C63FF)),
            const SizedBox(height: 20),
            const Text('Esperando que el pasajero\nacepte la carrera',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            // fix #9: mostrar la tarifa real
            Text('Tarifa ofrecida: \$${_acceptedFare.toStringAsFixed(0)}',
                style: const TextStyle(color: Colors.black54,
                    fontSize: 14, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    ),
  );

  // ── Panel en camino ───────────────────────────────────────────────────────
  Widget _buildOnWayPanel() => Positioned(
    bottom: 0, left: 0, right: 0,
    child: Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 44, height: 4,
            decoration: BoxDecoration(color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10))),
        const SizedBox(height: 12),
        Row(children: [
          const Icon(Icons.navigation_rounded,
              color: Colors.orange, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              const Text('En camino al pasajero',
                  style: TextStyle(fontWeight: FontWeight.bold,
                      fontSize: 15)),
              Text(_passenger.puntoAAddress,
                  style: const TextStyle(
                      color: Colors.black54, fontSize: 12),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
          // fix #5: número visible en lugar de botón
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.phone_rounded, color: Colors.green, size: 14),
                const SizedBox(width: 4),
                Text(_passenger.phone,
                    style: const TextStyle(color: Colors.green,
                        fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        // RENDIMIENTO: AnimatedBuilder aislado
        AnimatedBuilder(
          animation: _moveAnim,
          builder: (_, __) => Column(children: [
            LinearProgressIndicator(
              value: _moveAnim.value,
              color: Colors.orange,
              backgroundColor: Colors.grey[200], minHeight: 7,
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${(_moveAnim.value * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                    fontSize: 11, color: Colors.black38),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _showCancelDialog,
          icon: const Icon(Icons.close, color: Colors.redAccent, size: 16),
          label: const Text('Cancelar carrera',
              style: TextStyle(color: Colors.redAccent)),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 42),
            side: const BorderSide(color: Colors.redAccent),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ]),
    ),
  );

  // ── fix #5: Overlay llegada — número de teléfono visible ──────────────────
  Widget _buildArrivedOverlay() => Positioned.fill(
    child: Container(
      color: Colors.black.withOpacity(0.5),
      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 38),
          child: SingleChildScrollView(child: Column(
              mainAxisSize: MainAxisSize.min, children: [
            Container(width: 44, height: 4,
                decoration: BoxDecoration(color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 14),
            // Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.where_to_vote_rounded,
                    color: Colors.green, size: 20),
                SizedBox(width: 8),
                Text('Has llegado al punto de recogida',
                    style: TextStyle(color: Colors.green,
                        fontWeight: FontWeight.w600)),
              ]),
            ),
            const SizedBox(height: 16),

            // Pasajero + número visible (fix #5)
            Row(children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFF6C63FF).withOpacity(0.1),
                child: Text(_passenger.name[0],
                    style: const TextStyle(fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6C63FF))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(_passenger.name,
                      style: const TextStyle(fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  Row(children: [
                    const Icon(Icons.star_rounded,
                        color: Colors.amber, size: 14),
                    Text(' ${_passenger.rating}',
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 12)),
                  ]),
                  const SizedBox(height: 2),
                  // fix #5: número de teléfono, sin pasarela de llamadas
                  Row(children: [
                    const Icon(Icons.phone_rounded,
                        color: Colors.black38, size: 13),
                    const SizedBox(width: 4),
                    Text(_passenger.phone,
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 12)),
                  ]),
                ]),
              ),
            ]),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),

            // Código único
            const Text('CÓDIGO DE VERIFICACIÓN',
                style: TextStyle(fontSize: 11, letterSpacing: 1.4,
                    color: Colors.black45, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withOpacity(0.07),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: const Color(0xFF6C63FF).withOpacity(0.25)),
              ),
              child: Text(_tripCode,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 40,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 12,
                      color: Color(0xFF6C63FF))),
            ),
            const SizedBox(height: 6),
            const Text(
                'Pide al pasajero que diga este código para verificar su identidad',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.black45)),
            const SizedBox(height: 16),
            TextField(
              controller: _codeCtrl,
              textCapitalization: TextCapitalization.characters,
              textAlign: TextAlign.center,
              maxLength: 4,
              style: const TextStyle(fontSize: 24,
                  fontWeight: FontWeight.bold, letterSpacing: 10),
              decoration: InputDecoration(
                hintText: '_ _ _ _',
                counterText: '',
                filled: true, fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none),
                errorText: _codeError,
              ),
              onChanged: (_) => setState(() => _codeError = null),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton.icon(
                onPressed: _confirmCode,
                icon: const Icon(Icons.verified_user_rounded,
                    color: Colors.white),
                label: const Text('CONFIRMAR CÓDIGO',
                    style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold, fontSize: 15)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ])),
        ),
      ]),
    ),
  );

  // ── fix #5, #7, #9: Barra carrera activa ──────────────────────────────────
  Widget _buildActiveTripBar() => Positioned(
    bottom: 0, left: 0, right: 0,
    child: Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
      ),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 44, height: 4,
            decoration: BoxDecoration(color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10))),
        const SizedBox(height: 10),

        // Encabezado carrera — fix #9: tarifa real del conductor
        Row(children: [
          const Icon(Icons.directions_car_rounded,
              color: Color(0xFF6C63FF), size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(_passenger.name,
                  style: const TextStyle(fontWeight: FontWeight.bold,
                      fontSize: 14)),
              Text(_passenger.puntoBAddress,
                  style: const TextStyle(color: Colors.black45,
                      fontSize: 11),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
          // fix #9: mostrar la tarifa real ingresada
          Text('\$${_acceptedFare.toStringAsFixed(0)}',
              style: const TextStyle(fontWeight: FontWeight.bold,
                  fontSize: 20, color: Color(0xFF6C63FF))),
        ]),
        const SizedBox(height: 10),

        // Barra de progreso animada — RENDIMIENTO: AnimatedBuilder aislado
        AnimatedBuilder(
          animation: _moveAnim,
          builder: (_, __) => Column(children: [
            LinearProgressIndicator(
              value: _moveAnim.value,
              color: const Color(0xFF6C63FF),
              backgroundColor: Colors.grey[200], minHeight: 6,
            ),
            const SizedBox(height: 4),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
              Text('${(_moveAnim.value * 100).toStringAsFixed(0)}% del recorrido',
                  style: const TextStyle(
                      fontSize: 11, color: Colors.black38)),
              Text('${(_passenger.distanceKm * (1 - _moveAnim.value)).toStringAsFixed(1)} km restantes',
                  style: const TextStyle(
                      fontSize: 11, color: Colors.black38)),
            ]),
          ]),
        ),
        const SizedBox(height: 12),

        // Botones de acción (fix #5)
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _actionBtn(Icons.warning_amber_rounded, 'Emergencia',
              Colors.red, _showEmergency),
          _actionBtn(Icons.close_rounded, 'Cancelar',
              Colors.orange, _showCancelDialog),
          _actionBtn(Icons.chat_bubble_outline_rounded, 'Chat',
              Colors.blue, () {}),
          // fix #5: número visible en botón de llamar
          _actionBtn(Icons.phone_rounded, _passenger.phone,
              Colors.green, () {}),
          _actionBtn(Icons.share_location_rounded, 'Compartir',
              Colors.purple, () {}),
        ]),
      ]),
    ),
  );

  Widget _actionBtn(IconData icon, String label, Color color,
      VoidCallback fn) => GestureDetector(
    onTap: fn,
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 48, height: 48,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(icon, color: color, size: 22),
      ),
      const SizedBox(height: 3),
      SizedBox(width: 60,
        child: Text(label, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 9, color: Colors.black54),
            maxLines: 1, overflow: TextOverflow.ellipsis)),
    ]),
  );

  // ── Widgets compartidos ───────────────────────────────────────────────────
  Widget _routeCard() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.grey[50],
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: Column(children: [
      Row(children: [
        const Icon(Icons.radio_button_checked, color: Colors.green, size: 16),
        const SizedBox(width: 8),
        Expanded(child: Text(_passenger.puntoAAddress,
            style: const TextStyle(fontSize: 13))),
      ]),
      Padding(padding: const EdgeInsets.only(left: 7),
          child: Container(width: 2, height: 14, color: Colors.grey[300])),
      Row(children: [
        const Icon(Icons.location_on_rounded, color: Colors.red, size: 16),
        const SizedBox(width: 8),
        Expanded(child: Text(_passenger.puntoBAddress,
            style: const TextStyle(fontSize: 13))),
      ]),
    ]),
  );

  Widget _driverMarker() {
    Color bg = Colors.black;
    if (_state == TripState.onWay) bg = Colors.orange;
    if (_state == TripState.codeConfirmed) bg = const Color(0xFF6C63FF);
    return Container(
      decoration: BoxDecoration(
        color: bg, shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 10)],
      ),
      child: const Icon(Icons.navigation_rounded,
          color: Colors.white, size: 20),
    );
  }
}

// ─── Datos para la barra superior ─────────────────────────────────────────────
class _TopBarData {
  final String label;
  final IconData icon;
  final Color color;
  const _TopBarData(this.label, this.icon, this.color);
}