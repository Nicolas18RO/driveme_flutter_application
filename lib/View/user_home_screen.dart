import 'package:drive_me_application_v02/Models/user_model.dart';
import 'package:drive_me_application_v02/Services/auth_service.dart';
import 'package:drive_me_application_v02/Style/background_style.dart';
import 'package:drive_me_application_v02/View/request_ride_screen.dart';
import 'package:flutter/material.dart';

class UserHomeScreen extends StatelessWidget {
  final UserModel? userModel;

  const UserHomeScreen({super.key, this.userModel});

  @override
  Widget build(BuildContext context) {
    final email = userModel?.email ?? 'Pasajero';

    return Scaffold(
      body: Stack(
        children: [
          const Background(),
          const Positioned(
            top: -60,
            left: -60,
            child: ContainerBackground(),
          ),
          const Positioned(
            bottom: -60,
            right: -60,
            child: ContainerBackground(),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DriveMe Pasajero 📍',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: const TextStyle(
                              color: Color(0xffffe6d5),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        tooltip: 'Cerrar sesión',
                        icon: const Icon(Icons.logout, color: Colors.white),
                        onPressed: () async {
                          await AuthService().signOut();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // Tarjeta "¿A dónde vas?"
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white30),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.deepPurpleAccent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'ROL: PASAJERO / USUARIO',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const Spacer(),
                            const Icon(Icons.location_on, color: Colors.white70),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          '¿A dónde te diriges hoy?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RequestRideScreen(
                                  userModel: userModel ??
                                      UserModel(
                                        uid: 'guest',
                                        email: email,
                                        role: UserRole.usuario,
                                      ),
                                ),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.search, color: Colors.black54),
                                SizedBox(width: 8),
                                Text(
                                  'Buscar destino en el mapa...',
                                  style: TextStyle(color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Opciones principales
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      children: [
                        _buildMenuCard(
                          icon: Icons.local_taxi,
                          title: 'Pedir Viaje',
                          color: Colors.amberAccent,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RequestRideScreen(
                                  userModel: userModel ??
                                      UserModel(
                                        uid: 'guest',
                                        email: email,
                                        role: UserRole.usuario,
                                      ),
                                ),
                              ),
                            );
                          },
                        ),
                        _buildMenuCard(
                          icon: Icons.receipt_long,
                          title: 'Mis Viajes',
                          color: Colors.lightGreenAccent,
                          onTap: () {},
                        ),
                        _buildMenuCard(
                          icon: Icons.payment,
                          title: 'Métodos de Pago',
                          color: Colors.cyanAccent,
                          onTap: () {},
                        ),
                        _buildMenuCard(
                          icon: Icons.person_outline,
                          title: 'Mi Perfil',
                          color: Colors.pinkAccent,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withOpacity(0.2),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
