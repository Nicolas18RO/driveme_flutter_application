import 'package:drive_me_application_v02/Componets/ImageLoginOption.dart';
import 'package:drive_me_application_v02/Componets/MyButton.dart';
import 'package:drive_me_application_v02/Componets/MyTextField.dart';
import 'package:drive_me_application_v02/Componets/myTextField_Password.dart';
import 'package:drive_me_application_v02/Models/user_model.dart';
import 'package:drive_me_application_v02/Style/background_style.dart';
import 'package:drive_me_application_v02/ViewModels/auth_view_model.dart';
import 'package:flutter/material.dart';

class RegisterScreen extends StatefulWidget {
  final VoidCallback onTap;
  const RegisterScreen({super.key, required this.onTap});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final AuthViewModel _authViewModel = AuthViewModel();
  UserRole _selectedRole = UserRole.usuario;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    _authViewModel.dispose();
    super.dispose();
  }

  void mostrarMensajeError(String mensaje) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.deepPurple,
          title: Center(
            child: Text(
              mensaje,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
        );
      },
    );
  }

  Future<void> registrarSesion() async {
    final success = await _authViewModel.register(
      email: emailController.text,
      password: passwordController.text,
      confirmPassword: confirmPasswordController.text,
      role: _selectedRole,
    );

    if (!mounted) return;

    if (!success) {
      mostrarMensajeError(
          _authViewModel.errorMessage ?? 'Error al registrar usuario.');
      return;
    }

    // Mostrar modal informativo de confirmación y verificación de correo
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color.fromARGB(255, 120, 30, 140),
          title: const Text(
            '¡Registro Exitoso!',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          content: Text(
            'Tu cuenta como ${_selectedRole == UserRole.conductor ? "Conductor" : "Pasajero"} ha sido creada.\n\nSe ha enviado un correo de verificación a: ${emailController.text.trim()}',
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                widget.onTap(); // Ir a pantalla de login
              },
              child: const Text(
                'Ir al Login',
                style: TextStyle(
                    color: Colors.amberAccent, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> iniciarConGoogle() async {
    final success = await _authViewModel.loginWithGoogle(
      defaultRole: _selectedRole,
    );
    if (!mounted) return;
    if (!success && _authViewModel.errorMessage != null) {
      mostrarMensajeError(_authViewModel.errorMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          const Background(),

          // Decoraciones de fondo
          const Positioned(
              bottom: -50, left: -50, child: ContainerBackground()),
          const Positioned(
              top: -50, right: -50, child: ContainerBackground()),

          Align(
            alignment: Alignment.center,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  const Logo(),
                  const SizedBox(height: 15),

                  ContainerBlur(
                    height: 560,
                    width: 330,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 15),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            '¡Regístrate Ahora!',
                            style: TextStyle(
                                color: Color(0xffffe6d5),
                                fontSize: 22,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),

                          // Selector de Rol (Conductor vs Pasajero)
                          _buildRoleSelector(),

                          const SizedBox(height: 12),

                          // Campos de texto
                          MyTextField(
                            controller: emailController,
                            obscureText: false,
                            hintText: 'Correo electrónico',
                          ),

                          MyTextFielPassword(
                            controller: passwordController,
                            hintText: 'Contraseña',
                          ),

                          MyTextFielPassword(
                            controller: confirmPasswordController,
                            hintText: 'Confirmar contraseña',
                          ),

                          const SizedBox(height: 10),

                          // Botón de registro / indicador de carga
                          ListenableBuilder(
                            listenable: _authViewModel,
                            builder: (context, _) {
                              if (_authViewModel.isLoading) {
                                return const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                  ),
                                );
                              }
                              return MyButton(
                                onTap: registrarSesion,
                                text: 'Registrar',
                              );
                            },
                          ),

                          const SizedBox(height: 15),
                          const Text_Continua_Con(),

                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ImageLoginOption(
                                onTap: iniciarConGoogle,
                                imagePath: 'lib/Images/Google_Logo.png',
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                '¿Ya tienes una cuenta?',
                                style: TextStyle(color: Color(0xfff7e6ff)),
                              ),
                              const SizedBox(width: 5),
                              GestureDetector(
                                onTap: widget.onTap,
                                child: const Text(
                                  'Inicia Ahora',
                                  style: TextStyle(
                                      color: Colors.lightBlueAccent,
                                      fontWeight: FontWeight.bold),
                                ),
                              )
                            ],
                          )
                        ],
                      ),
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

  Widget _buildRoleSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _roleOptionButton(
            role: UserRole.usuario,
            label: 'Pasajero',
            icon: Icons.person,
          ),
          const SizedBox(width: 4),
          _roleOptionButton(
            role: UserRole.conductor,
            label: 'Conductor',
            icon: Icons.drive_eta,
          ),
        ],
      ),
    );
  }

  Widget _roleOptionButton({
    required UserRole role,
    required String label,
    required IconData icon,
  }) {
    final isSelected = _selectedRole == role;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRole = role;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepPurpleAccent : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.deepPurpleAccent.withOpacity(0.5),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : Colors.white70,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
