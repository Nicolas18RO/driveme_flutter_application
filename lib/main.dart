import 'package:drive_me_application_v02/Login%20Module/Model/login_view_model.dart';
import 'package:drive_me_application_v02/Login%20Module/View/auth_screen.dart';
import 'package:drive_me_application_v02/Login%20Module/View/register_screen.dart';
import 'package:drive_me_application_v02/User%20Module/Customer/Screen/CustomersRole_Screen.dart';
import 'package:drive_me_application_v02/User%20Module/Driver/Screen/DriversRole_Screen.dart';
import 'package:drive_me_application_v02/User%20Module/Driver/Vehicle/Screen/VehicleDriver_screen.dart';
import 'package:drive_me_application_v02/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drive_me_application_v02/Home Module/Screen/home_screen.dart';
import 'package:mapbox_search/mapbox_search.dart'; // 👈 nuevo import

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 👇 Inicializa la API de Mapbox Search (para autocompletar direcciones)
  MapBoxSearch.init(
    'pk.eyJ1Ijoibmljb2xhczExOHJvIiwiYSI6ImNtYmtjN2xwZzA3Z3Yya3B4cmpldXZsNWsifQ.5O7yMEJ2kWanOhBfugmNvw',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoginViewModel(),
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: HomeScreen(), //AuthScreen(),
      ),
    );
  }
}
