import 'package:drive_me_application_v02/Models/user_model.dart';
import 'package:drive_me_application_v02/Services/auth_service.dart';
import 'package:drive_me_application_v02/Style/background_style.dart';
import 'package:drive_me_application_v02/View/driver_rides_screen.dart';
import 'package:flutter/material.dart';

class DriverHomeScreen extends StatelessWidget {
  final UserModel? userModel;

  const DriverHomeScreen({super.key, this.userModel});

  @override
  Widget build(BuildContext context) {
    final email = userModel?.email ?? 'Conductor';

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
                            'Panel del Conductor 🚗',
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

                  // Tarjeta informativa de estado
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DriverRidesScreen(
                            userModel: userModel ??
                                UserModel(
                                  uid: 'guest_driver',
                                  email: email,
                                  role: UserRole.conductor,
                                ),
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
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
                                  color: Colors.greenAccent.shade700,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'ROL: CONDUCTOR',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              const Icon(Icons.verified_user,
                                  color: Colors.white70),
                            ],
                          ),
                          const SizedBox(height: 14),
                          const Row(
                            children: [
                              Text(
                                'Listo para recibir viajes',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Spacer(),
                              Icon(Icons.arrow_forward_ios,
                                  color: Colors.white70, size: 16),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Toca aquí para ver y aceptar solicitudes de pasajeros.',
                            style: TextStyle(
                              color: Color(0xfff7e6ff),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Accesos rápidos
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      children: [
                        _buildMenuCard(
                          icon: Icons.navigation_rounded,
                          title: 'Iniciar Ruta',
                          color: Colors.amber,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DriverRidesScreen(
                                  userModel: userModel ??
                                      UserModel(
                                        uid: 'guest_driver',
                                        email: email,
                                        role: UserRole.conductor,
                                      ),
                                ),
                              ),
                            );
                          },
                        ),
                        _buildMenuCard(
                          icon: Icons.history,
                          title: 'Historial',
                          color: Colors.cyanAccent,
                          onTap: () {},
                        ),
                        _buildMenuCard(
                          icon: Icons.attach_money,
                          title: 'Ganancias',
                          color: Colors.lightGreenAccent,
                          onTap: () {},
                        ),
                        _buildMenuCard(
                          icon: Icons.person,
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
