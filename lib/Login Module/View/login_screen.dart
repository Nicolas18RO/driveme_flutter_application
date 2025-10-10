import 'package:drive_me_application_v02/Componets/error_message.dart';
import 'package:drive_me_application_v02/Componets/imageLoginOption.dart';
import 'package:drive_me_application_v02/Componets/MyButton.dart';
import 'package:drive_me_application_v02/Componets/MyTextField.dart';
import 'package:drive_me_application_v02/Componets/myTextField_Password.dart';
import 'package:drive_me_application_v02/User%20Module/Screen/Role_Selection_Screen.dart';
import 'package:drive_me_application_v02/Login%20Module/Style/background_style.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Model/login_view_model.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onTap;
  const LoginScreen({super.key, required this.onTap});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loginViewModel = Provider.of<LoginViewModel>(context);

    return Scaffold(
      body: Stack(
        children: <Widget>[
          // Background
          const Background(),
          // ContainerBackground top-left
          Positioned(
            top: -60,
            left: -60,
            child: Transform.rotate(
              angle: 4.4,
              child: const ContainerBackground(),
            ),
          ),
          // ContainerBackground bottom-right
          Positioned(
            bottom: -60,
            right: -90,
            child: Transform.rotate(
              angle: 4.3,
              child: const ContainerBackground(),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Logo
                  const Logo(),
                  const SizedBox(height: 20),
                  // ContainerBlur
                  SingleChildScrollView(
                    child: ContainerBlur(
                      heigthContainerBlur: 480,
                      widthContainerBlur: 300,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (loginViewModel.isLoading)
                            const Center(child: CircularProgressIndicator()),
                          if (loginViewModel.errorMessage != null)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 8.0),
                              child: Text(
                                loginViewModel.errorMessage!,
                                style: const TextStyle(color: Colors.red),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          // TextField e-mail
                          MyTextField(
                            controller: emailController,
                            obscureText: false,
                            hintText: 'e-mail',
                            keyboardType: TextInputType.text,
                          ),
                          // TextField Password
                          MyTextFielPassword(
                            controller: passwordController,
                            hintText: 'Password',
                          ),
                          // Button Login
                          const SizedBox(height: 10),
                          MyButton(
                            onTap: () async {
                              await loginViewModel.signInWithEmail(
                                emailController.text,
                                passwordController.text,
                              );
                              if (loginViewModel.user != null) {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const RoleSelectionScreen(),
                                  ),
                                );
                              } else if (loginViewModel.errorMessage != null) {
                                mostrarMensajeError(
                                    context, loginViewModel.errorMessage!);
                              }
                            },
                            text: 'Login',
                          ),
                          // Text Continua Con...
                          const SizedBox(height: 65),
                          const Text_Continua_Con(),
                          // Login with Google
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ImageLoginOption(
                                onTap: () async {
                                  await loginViewModel.signInWithGoogle();
                                  if (loginViewModel.user != null) {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const RoleSelectionScreen(),
                                      ),
                                    );
                                  } else if (loginViewModel.errorMessage !=
                                      null) {
                                    mostrarMensajeError(
                                        context, loginViewModel.errorMessage!);
                                  }
                                },
                                imagePath: 'lib/Images/Google_Logo.png',
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'No estás registrado?',
                                style: TextStyle(color: Color(0xfff7e6ff)),
                              ),
                              const SizedBox(width: 5),
                              GestureDetector(
                                onTap: widget.onTap,
                                child: const Text(
                                  'Regístrate Ahora',
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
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
