import 'package:drive_me_application_v02/Componets/ImageLoginOption.dart';
import 'package:drive_me_application_v02/Componets/MyButton.dart';
import 'package:drive_me_application_v02/Componets/MyTextField.dart';
import 'package:drive_me_application_v02/Componets/myTextField_Password.dart';
import 'package:drive_me_application_v02/Style/background_style.dart';
import 'package:drive_me_application_v02/ViewModels/auth_view_model.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onTap;
  const LoginScreen({super.key, required this.onTap});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final AuthViewModel _authViewModel = AuthViewModel();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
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
              style: const TextStyle(color: Colors.white, fontSize: 15),
              textAlign: TextAlign.center,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Entendido',
                style: TextStyle(color: Colors.white),
              ),
            )
          ],
        );
      },
    );
  }

  void mostrarDialogoVerificacion() {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.deepPurple,
          title: const Text(
            'Correo no verificado',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'Debes verificar tu correo electrónico antes de iniciar sesión.\n\n¿Deseas que te reenviemos el correo de verificación?',
            style: TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: Colors.white)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final sent = await _authViewModel.resendVerificationEmail();
                if (mounted) {
                  mostrarMensajeError(
                    sent
                        ? 'Se ha reenviado el correo de verificación. Revisa tu bandeja de entrada.'
                        : 'No se pudo reenviar el correo. Intenta de nuevo más tarde.',
                  );
                }
              },
              child: const Text(
                'Reenviar',
                style: TextStyle(
                    color: Colors.amberAccent, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> iniciarSesion() async {
    final success = await _authViewModel.login(
      email: emailController.text,
      password: passwordController.text,
    );

    if (!mounted) return;

    if (!success) {
      if (_authViewModel.errorMessage != null &&
          _authViewModel.errorMessage!.contains('verificar')) {
        mostrarDialogoVerificacion();
      } else {
        mostrarMensajeError(
          _authViewModel.errorMessage ?? 'Error al iniciar sesión.',
        );
      }
    }
  }

  Future<void> iniciarConGoogle() async {
    final success = await _authViewModel.loginWithGoogle();
    if (!mounted) return;
    if (!success && _authViewModel.errorMessage != null) {
      mostrarMensajeError(_authViewModel.errorMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          // Background
          const Background(),

          // Decoraciones de fondo
          Positioned(
            top: -60,
            left: -60,
            child: Transform.rotate(
              angle: 4.4,
              child: const ContainerBackground(),
            ),
          ),
          Positioned(
            bottom: -60,
            right: -60,
            child: Transform.rotate(
              angle: 4.4,
              child: const ContainerBackground(),
            ),
          ),

          Align(
            alignment: Alignment.center,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  const Logo(),
                  const SizedBox(height: 15),

                  ContainerBlur(
                    height: 500,
                    width: 320,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 15),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            '¡Bienvenido de Nuevo!',
                            style: TextStyle(
                              color: Color(0xffffe6d5),
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Textfield e-mail
                          MyTextField(
                            controller: emailController,
                            obscureText: false,
                            hintText: 'Correo electrónico',
                          ),

                          // Textfield Password
                          MyTextFielPassword(
                            controller: passwordController,
                            hintText: 'Contraseña',
                          ),

                          const SizedBox(height: 15),

                          // Botón de Login / Indicador de carga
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
                                onTap: iniciarSesion,
                                text: 'Iniciar Sesión',
                              );
                            },
                          ),

                          const SizedBox(height: 25),
                          const Text_Continua_Con(),

                          const SizedBox(height: 15),

                          // Botón Google
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ImageLoginOption(
                                onTap: iniciarConGoogle,
                                imagePath: 'lib/Images/Google_Logo.png',
                              ),
                            ],
                          ),

                          const SizedBox(height: 15),

                          // Enlace a Registro
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                '¿No eres miembro?',
                                style: TextStyle(color: Color(0xfff7e6ff)),
                              ),
                              const SizedBox(width: 5),
                              GestureDetector(
                                onTap: widget.onTap,
                                child: const Text(
                                  'Regístrate ahora',
                                  style: TextStyle(
                                    color: Colors.lightBlueAccent,
                                    fontWeight: FontWeight.bold,
                                  ),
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
}
