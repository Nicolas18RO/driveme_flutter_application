import 'package:drive_me_application_v02/Login%20Module/Model/login_view_model.dart';
import 'package:drive_me_application_v02/Login%20Module/View/auth_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide ChangeNotifierProvider;
import 'package:provider/provider.dart';
import 'package:drive_me_application_v02/Home Module/Screen/home_screen.dart';
import 'package:drive_me_application_v02/User Module/Driver/Screen/home_screen_driver.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: 'assets/chatbot.env');
  } catch (_) {
    // Permite ejecutar la app sin el asset en entornos atípicos; el chatbot avisará si falta la clave.
  }
  await Firebase.initializeApp();
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoginViewModel(),
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: HomeScreenDriver(), // your auth screen uses FirebaseAuth
      ),
    );
  }
}
