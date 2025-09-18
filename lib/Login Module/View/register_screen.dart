import 'package:drive_me_application_v02/Componets/error_message.dart';
import 'package:drive_me_application_v02/Componets/imageLoginOption.dart';
import 'package:drive_me_application_v02/Componets/MyButton.dart';
import 'package:drive_me_application_v02/Componets/MyTextField.dart';
import 'package:drive_me_application_v02/Componets/myTextField_Password.dart';
import 'package:drive_me_application_v02/Login%20Module/Model/register_view_model.dart';
import 'package:drive_me_application_v02/Login%20Module/Style/background_style.dart';
import 'package:drive_me_application_v02/Login%20Module/View/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../User Module/Screen/Role_Selection_Screen.dart';

class RegisterScreen extends StatefulWidget {
  final VoidCallback onTap;
  const RegisterScreen({super.key, required this.onTap});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RegisterViewModel(),
      child: Consumer<RegisterViewModel>(
        builder: (context, viewModel, child) {
          return Scaffold(
            body: Stack(
              children: [
                //Backgorund
                const Background(),

                //Contianer bottom-left
                const Positioned(
                    bottom: -50, left: -50, child: ContainerBackground()),

                //Container top-right
                const Positioned(
                    top: -50, right: -50, child: ContainerBackground()),

                Align(
                  alignment: Alignment.center,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        //Logo
                        //Logo
                        const Logo(),
                        const SizedBox(height: 20),

                        //ContainerBlur
                        ContainerBlur(
                          heigthContainerBlur: 480,
                          widthContainerBlur: 300,
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                //Text Register Now!
                                const Text(
                                  'Register Now!',
                                  style: TextStyle(
                                      color: Color(0xffffe6d5),
                                      fontSize: 25,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 0),

                                //TextFiel e-mail
                                MyTextField(
                                  controller: viewModel.emailController,
                                  obscureText: false,
                                  hintText: 'e-mail',
                                  keyboardType: TextInputType.text,
                                ),

                                //TextFiel Passsword
                                MyTextFielPassword(
                                    controller: viewModel.passwordController,
                                    hintText: 'Enter your password'),

                                //TextFiel Confirm Password
                                MyTextFielPassword(
                                    controller:
                                        viewModel.confirmPasswordController,
                                    hintText: 'Confirm your password'),

                                //Button Register
                                const SizedBox(height: 10),
                                viewModel.isLoading
                                    ? const CircularProgressIndicator()
                                    : MyButton(
                                        onTap: () async {
                                          User? user = await viewModel
                                              .registerWithEmail();
                                          if (viewModel.errorMessage != null) {
                                            mostrarMensajeError(context,
                                                viewModel.errorMessage!);
                                          } else if (user != null) {
                                            showDialog(
                                              context: context,
                                              builder: (context) {
                                                return AlertDialog(
                                                  backgroundColor:
                                                      const Color.fromARGB(
                                                          255, 198, 178, 233),
                                                  title: const Text(
                                                    'Verificación de correo',
                                                    style: TextStyle(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                  content: Text(
                                                    'Se ha enviado un correo de verificación a: ${user.email}',
                                                    style: const TextStyle(
                                                        color: Colors.white),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () {
                                                        Navigator.pop(context);
                                                        Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                            builder: (context) =>
                                                                LoginScreen(
                                                                    onTap:
                                                                        () {}),
                                                          ),
                                                        );
                                                      },
                                                      child: const Text(
                                                        'OK',
                                                        style: TextStyle(
                                                            color: Colors.black,
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold),
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              },
                                            );
                                          }
                                        },
                                        text: 'Register',
                                      ),

                                //Text Continua Con...
                                const SizedBox(height: 35),
                                const Text_Continua_Con(),

                                //Login with google
                                const SizedBox(height: 20),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    ImageLoginOption(
                                      onTap: () async {
                                        await Provider.of<RegisterViewModel>(
                                          context,
                                          listen: false,
                                        ).signInWithGoogle();
                                        if (!mounted) return;
                                        final viewModel =
                                            Provider.of<RegisterViewModel>(
                                                context,
                                                listen: false);
                                        if (viewModel.errorMessage != null) {
                                          mostrarMensajeError(
                                              context, viewModel.errorMessage!);
                                        } else if (viewModel.user != null) {
                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  const RoleSelectionScreen(),
                                            ),
                                          );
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
                                      'Ya tienes una cuenta?',
                                      style:
                                          TextStyle(color: Color(0xfff7e6ff)),
                                    ),
                                    const SizedBox(width: 5),
                                    GestureDetector(
                                      onTap: widget.onTap,
                                      child: const Text(
                                        'Inicia Ahora',
                                        style: TextStyle(
                                            color: Colors.blue,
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
        },
      ),
    );
  }
}
