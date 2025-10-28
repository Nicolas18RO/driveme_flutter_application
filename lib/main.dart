import 'package:drive_me_application_v02/Login%20Module/Model/login_view_model.dart';
import 'package:drive_me_application_v02/Login%20Module/View/auth_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding
      .ensureInitialized(); // <-- ensure platform channels ready
  await Firebase
      .initializeApp(); // initialize firebase before using FirebaseAuth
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
        home: AuthScreen(), // your auth screen uses FirebaseAuth
      ),
    );
  }
}
