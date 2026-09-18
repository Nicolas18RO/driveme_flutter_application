import 'package:drive_me_application_v02/Models/user_model.dart';
import 'package:drive_me_application_v02/Services/user_service.dart';
import 'package:drive_me_application_v02/Style/background_style.dart';
import 'package:drive_me_application_v02/View/_login_or_register.dart';
import 'package:drive_me_application_v02/View/driver_home_screen.dart';
import 'package:drive_me_application_v02/View/user_home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Si la conexión con Firebase aún está cargando
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _LoadingScreen();
          }

          // Usuario NO autenticado -> Mostrar login / registro
          if (!snapshot.hasData || snapshot.data == null) {
            return const LoginOrRegisterPage();
          }

          final user = snapshot.data!;

          // Usuario autenticado -> Consultar su rol en la base de datos
          return FutureBuilder<UserModel?>(
            future: UserService().getUser(user.uid),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const _LoadingScreen();
              }

              final userModel = userSnapshot.data;

              // Redirigir según el rol
              if (userModel != null && userModel.role == UserRole.conductor) {
                return DriverHomeScreen(userModel: userModel);
              }

              // Por defecto o si el rol es usuario/pasajero
              return UserHomeScreen(
                userModel: userModel ??
                    UserModel(
                      uid: user.uid,
                      email: user.email ?? '',
                      role: UserRole.usuario,
                    ),
              );
            },
          );
        },
      ),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Stack(
      children: [
        Background(),
        Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
