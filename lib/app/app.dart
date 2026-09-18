import 'package:drive_me_application_v02/app/router/app_router.dart';
import 'package:drive_me_application_v02/app/theme/app_theme.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:drive_me_application_v02/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class DriveMeApp extends StatefulWidget {
  const DriveMeApp({super.key});

  @override
  State<DriveMeApp> createState() => _DriveMeAppState();
}

class _DriveMeAppState extends State<DriveMeApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final authViewModel = context.read<AuthViewModel>();
    _router = createAppRouter(authViewModel);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'DriveMe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      scaffoldMessengerKey: NotificationService.messengerKey,
      routerConfig: _router,
    );
  }
}
