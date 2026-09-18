import 'package:drive_me_application_v02/features/auth/view/login_view.dart';
import 'package:drive_me_application_v02/features/auth/view/register_view.dart';
import 'package:drive_me_application_v02/features/auth/view/select_role_view.dart';
import 'package:drive_me_application_v02/features/auth/view/verificar_correo_view.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:drive_me_application_v02/features/conductor/view/gestion_documentos_view.dart';
import 'package:drive_me_application_v02/features/conductor/view/historial_conductor_view.dart';
import 'package:drive_me_application_v02/features/conductor/view/home_conductor_view.dart';
import 'package:drive_me_application_v02/features/conductor/view/perfil_conductor_view.dart';
import 'package:drive_me_application_v02/features/conductor/view/resumen_ganancias_view.dart';
import 'package:drive_me_application_v02/features/conductor/view/viaje_activo_conductor_view.dart';
import 'package:drive_me_application_v02/features/pasajero/view/buscando_conductor_view.dart';
import 'package:drive_me_application_v02/features/pasajero/view/calificar_viaje_view.dart';
import 'package:drive_me_application_v02/features/pasajero/view/detalle_viaje_view.dart';
import 'package:drive_me_application_v02/features/pasajero/view/gestion_contactos_view.dart';
import 'package:drive_me_application_v02/features/pasajero/view/historial_viajes_view.dart';
import 'package:drive_me_application_v02/features/pasajero/view/home_pasajero_view.dart';
import 'package:drive_me_application_v02/features/pasajero/view/perfil_pasajero_view.dart';
import 'package:drive_me_application_v02/features/pasajero/view/resumen_viaje_view.dart';
import 'package:drive_me_application_v02/features/pasajero/view/solicitar_viaje_view.dart';
import 'package:drive_me_application_v02/features/pasajero/view/viaje_en_curso_view.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

GoRouter createAppRouter(AuthViewModel authViewModel) {
  return GoRouter(
    initialLocation: '/select-role',
    refreshListenable: authViewModel,
    redirect: (BuildContext context, GoRouterState state) {
      final isAuthenticated = authViewModel.isAuthenticated;
      final currentUsuario = authViewModel.currentUsuario;
      final location = state.uri.path;

      final isAuthRoute = location == '/select-role' ||
          location == '/login' ||
          location == '/register';

      // Si no está autenticado y trata de entrar a rutas protegidas
      if (!isAuthenticated && !isAuthRoute) {
        return '/select-role';
      }

      // Guard: Si está autenticado pero no ha verificado su correo
      final isEmailVerified = authViewModel.isEmailVerified;
      if (isAuthenticated && !isEmailVerified) {
        if (location != '/verificar-correo') {
          return '/verificar-correo';
        }
        return null; // Permitir permanecer en /verificar-correo
      }

      // Si ya está autenticado y verificado, y está en pantallas de login/registro/roles/verificar-correo
      if (isAuthenticated && isEmailVerified && (isAuthRoute || location == '/verificar-correo')) {
        if (currentUsuario != null && currentUsuario.isConductor) {
          return '/conductor/home';
        } else {
          return '/pasajero/home';
        }
      }

      // Route Guard por Rol: Un pasajero no puede entrar a /conductor/*
      if (isAuthenticated && currentUsuario != null && currentUsuario.isPasajero) {
        if (location.startsWith('/conductor')) {
          return '/pasajero/home';
        }
      }

      // Route Guard por Rol: Un conductor no puede entrar a /pasajero/*
      if (isAuthenticated && currentUsuario != null && currentUsuario.isConductor) {
        if (location.startsWith('/pasajero')) {
          return '/conductor/home';
        }
      }

      return null;
    },
    routes: [
      // Rutas de autenticación
      GoRoute(
        path: '/select-role',
        name: 'select-role',
        builder: (context, state) => const SelectRoleView(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterView(),
      ),
      GoRoute(
        path: '/verificar-correo',
        name: 'verificar-correo',
        builder: (context, state) => const VerificarCorreoView(),
      ),

      // Rutas del Pasajero
      GoRoute(
        path: '/pasajero/home',
        name: 'pasajero-home',
        builder: (context, state) => const HomePasajeroView(),
      ),
      GoRoute(
        path: '/pasajero/solicitar-viaje',
        name: 'solicitar-viaje',
        builder: (context, state) => const SolicitarViajeView(),
      ),
      GoRoute(
        path: '/pasajero/buscando/:rideId',
        name: 'buscando-conductor',
        builder: (context, state) {
          final rideId = state.pathParameters['rideId'] ?? '';
          return BuscandoConductorView(rideId: rideId);
        },
      ),
      GoRoute(
        path: '/pasajero/viaje-en-curso/:rideId',
        name: 'pasajero-viaje-en-curso',
        builder: (context, state) {
          final rideId = state.pathParameters['rideId'] ?? '';
          return ViajeEnCursoView(rideId: rideId);
        },
      ),
      GoRoute(
        path: '/pasajero/resumen/:rideId',
        name: 'resumen-viaje',
        builder: (context, state) {
          final rideId = state.pathParameters['rideId'] ?? '';
          return ResumenViajeView(rideId: rideId);
        },
      ),
      GoRoute(
        path: '/pasajero/historial',
        name: 'pasajero-historial',
        builder: (context, state) => const HistorialViajesView(),
      ),
      GoRoute(
        path: '/pasajero/viaje/:rideId',
        name: 'pasajero-detalle-viaje',
        builder: (context, state) {
          final rideId = state.pathParameters['rideId'] ?? '';
          return DetalleViajeView(rideId: rideId);
        },
      ),
      GoRoute(
        path: '/pasajero/calificar/:rideId',
        name: 'pasajero-calificar-viaje',
        builder: (context, state) {
          final rideId = state.pathParameters['rideId'] ?? '';
          return CalificarViajeView(rideId: rideId);
        },
      ),
      GoRoute(
        path: '/pasajero/perfil',
        name: 'pasajero-perfil',
        builder: (context, state) => const PerfilPasajeroView(),
      ),
      GoRoute(
        path: '/pasajero/contactos',
        name: 'pasajero-contactos',
        builder: (context, state) => const GestionContactosView(),
      ),


      // Rutas del Conductor
      GoRoute(
        path: '/conductor/home',
        name: 'conductor-home',
        builder: (context, state) => const HomeConductorView(),
      ),
      GoRoute(
        path: '/conductor/viaje-activo/:rideId',
        name: 'conductor-viaje-activo',
        builder: (context, state) {
          final rideId = state.pathParameters['rideId'] ?? '';
          return ViajeActivoConductorView(rideId: rideId);
        },
      ),
      GoRoute(
        path: '/conductor/documentos',
        name: 'conductor-documentos',
        builder: (context, state) => const GestionDocumentosView(),
      ),
      GoRoute(
        path: '/conductor/ganancias',
        name: 'conductor-ganancias',
        builder: (context, state) => const ResumenGananciasView(),
      ),
      GoRoute(
        path: '/conductor/historial',
        name: 'conductor-historial',
        builder: (context, state) => const HistorialConductorView(),
      ),
      GoRoute(
        path: '/conductor/perfil',
        name: 'conductor-perfil',
        builder: (context, state) => const PerfilConductorView(),
      ),
    ],
  );
}
