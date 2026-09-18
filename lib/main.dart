import 'package:drive_me_application_v02/app/app.dart';
import 'package:drive_me_application_v02/core/di/injector.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:drive_me_application_v02/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar localización de fechas y números para Colombia (COP)
  await initializeDateFormatting('es_CO', null);
  Intl.defaultLocale = 'es_CO';

  // Inicializar Firebase con las opciones de la plataforma actual
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Inicializar inyección de dependencias con GetIt
  await setupLocator();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(
            authRepository: getIt(),
            usuarioRepository: getIt(),
          ),
        ),
      ],
      child: const DriveMeApp(),
    ),
  );
}
