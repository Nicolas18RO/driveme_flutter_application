import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:location/location.dart';
import 'dart:convert';
import 'dart:math' as math;

const MAPBOX_ACCESS_TOKEN =
    'pk.eyJ1Ijoibmljb2xhczExOHJvIiwiYSI6ImNtYmtjN2xwZzA3Z3Yya3B4cmpldXZsNWsifQ.5O7yMEJ2kWanOhBfugmNvw';

const myPosition = LatLng(5.309026, -73.817871);
const Color primaryColor = Color(0xFF6C63FF);
const Color accentColor = Color(0xFFFF6584);
const Color textColor = Color(0xFF2B2B2B);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final Location _location = Location();
  final MapController _mapController = MapController();

  LatLng? _currentLocation;
  double _currentHeading = 0.0; // Dirección del dispositivo
  LatLng? _startPoint;
  LatLng? _endPoint;
  List<LatLng> _routePoints = [];

  bool _isSelectingRoute = false;
  bool _isSearchingDrivers = false;
  int _selectedIndex = 0;

  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _initLocation();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _initLocation() async {
    bool serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) return;
    }

    PermissionStatus permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) return;
    }

    final locData = await _location.getLocation();
    setState(() {
      _currentLocation = LatLng(locData.latitude!, locData.longitude!);
      _currentHeading = locData.heading ?? 0.0;
    });

    _location.onLocationChanged.listen((loc) {
      if (loc.latitude != null && loc.longitude != null) {
        setState(() {
          _currentLocation = LatLng(loc.latitude!, loc.longitude!);
          _currentHeading = loc.heading ?? _currentHeading;
        });
      }
    });
  }

  Future<void> _getRoute() async {
    if (_startPoint == null || _endPoint == null) return;

    final url =
        'https://api.mapbox.com/directions/v5/mapbox/driving/${_startPoint!.longitude},${_startPoint!.latitude};${_endPoint!.longitude},${_endPoint!.latitude}?geometries=geojson&access_token=$MAPBOX_ACCESS_TOKEN';

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final coordinates = data['routes'][0]['geometry']['coordinates'] as List;

      setState(() {
        _routePoints = coordinates
            .map((coord) => LatLng(coord[1].toDouble(), coord[0].toDouble()))
            .toList();
      });

      _showSearchingDrivers();
    }
  }

  void _onTapMap(TapPosition tapPosition, LatLng point) {
    if (!_isSelectingRoute) return;

    if (_endPoint == null) {
      setState(() {
        _startPoint = _currentLocation;
        _endPoint = point;
      });
      _showConfirmRouteModal();
    }
  }

  void _showConfirmRouteModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.route, color: primaryColor, size: 45),
            const SizedBox(height: 15),
            const Text(
              'Confirmar Ruta',
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 12),
            const Text(
              'Tu ubicación será el punto de partida.\n\n¿Deseas generar esta ruta?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.black54),
            ),
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    await _getRoute();
                    setState(() => _isSelectingRoute = false);
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30))),
                  icon: const Icon(Icons.check, color: Colors.white),
                  label: const Text('Confirmar',
                      style: TextStyle(color: Colors.white)),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      _startPoint = null;
                      _endPoint = null;
                      _routePoints.clear();
                      _isSelectingRoute = false;
                    });
                  },
                  style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: primaryColor, width: 2),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30))),
                  icon: const Icon(Icons.cancel, color: primaryColor),
                  label: const Text('Cancelar',
                      style: TextStyle(color: primaryColor)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSearchingDrivers() {
    setState(() => _isSearchingDrivers = true);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(primaryColor)),
            SizedBox(height: 20),
            Text('Buscando conductores...', textAlign: TextAlign.center),
          ],
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pop(context);
        setState(() => _isSearchingDrivers = false);
      }
    });
  }

  void _showRouteHelpDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Crear una ruta',
            style: TextStyle(
                color: textColor, fontWeight: FontWeight.bold, fontSize: 18)),
        content: const Text(
          '🚗 Tu ubicación será el punto de origen.\n\n'
          '📍 Toca en el mapa el lugar al que deseas ir.',
          style: TextStyle(fontSize: 16, color: Colors.black54, height: 1.5),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _isSelectingRoute = true;
                _startPoint = _currentLocation;
                _endPoint = null;
                _routePoints.clear();
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
            ),
            child: const Text('Comenzar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _currentLocation ?? myPosition,
                initialZoom: 16.5,
                minZoom: 3,
                maxZoom: 20,
                onTap: _onTapMap,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://api.mapbox.com/styles/v1/mapbox/streets-v12/tiles/{z}/{x}/{y}?access_token=$MAPBOX_ACCESS_TOKEN',
                ),
                if (_routePoints.isNotEmpty)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: _routePoints,
                        color: primaryColor,
                        strokeWidth: 6,
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    if (_currentLocation != null)
                      Marker(
                        point: _currentLocation!,
                        width: 60,
                        height: 60,
                        child: AnimatedBuilder(
                          animation: _pulseAnimation,
                          builder: (context, child) {
                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 40 + (_pulseAnimation.value * 30),
                                  height: 40 + (_pulseAnimation.value * 30),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.blue.withOpacity(
                                        0.3 - _pulseAnimation.value * 0.3),
                                  ),
                                ),
                                Transform.rotate(
                                  angle: (_currentHeading) * math.pi / 180,
                                  child: Icon(Icons.navigation_rounded,
                                      color: Colors.blueAccent, size: 30),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    if (_endPoint != null)
                      Marker(
                        point: _endPoint!,
                        width: 50,
                        height: 50,
                        child: const Icon(Icons.flag,
                            color: accentColor, size: 35),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // BOTONES MAPA
          Positioned(
            bottom: 150,
            right: 20,
            child: Column(
              children: [
                _mapButton(Icons.my_location, () {
                  if (_currentLocation != null) {
                    _mapController.move(_currentLocation!, 17);
                  }
                }),
                const SizedBox(height: 10),
                _mapButton(Icons.add, () {
                  _mapController.move(
                      _mapController.camera.center, _mapController.camera.zoom + 1);
                }),
                const SizedBox(height: 10),
                _mapButton(Icons.remove, () {
                  _mapController.move(
                      _mapController.camera.center, _mapController.camera.zoom - 1);
                }),
              ],
            ),
          ),

          // BOTÓN CREAR RUTA
          Positioned(
            bottom: 100,
            left: 20,
            right: 20,
            child: ElevatedButton.icon(
              onPressed: _showRouteHelpDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shadowColor: Colors.black26,
                elevation: 6,
              ),
              icon: const Icon(Icons.alt_route, color: Colors.white),
              label: const Text('Crear nueva ruta',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16)),
            ),
          ),

          // BARRA SUPERIOR
          Positioned(
            top: 45,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("DriveMe",
                    style: TextStyle(
                        color: textColor,
                        fontSize: 26,
                        fontWeight: FontWeight.bold)),
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon:
                        const Icon(Icons.person_outline, color: primaryColor),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _bottomNav(),
    );
  }

  Widget _mapButton(IconData icon, VoidCallback onPressed) {
    return FloatingActionButton(
      heroTag: icon.toString(),
      mini: true,
      backgroundColor: Colors.white,
      onPressed: onPressed,
      child: Icon(icon, color: primaryColor),
    );
  }

  Widget _bottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -3))
        ],
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        currentIndex: _selectedIndex,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded, size: 28), label: 'Inicio'),
          BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded, size: 28), label: 'Historial'),
          BottomNavigationBarItem(
              icon: Icon(Icons.favorite_rounded, size: 28), label: 'Favoritos'),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings_rounded, size: 28), label: 'Ajustes'),
        ],
      ),
    );
  }
}
