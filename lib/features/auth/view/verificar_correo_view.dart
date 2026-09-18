import 'dart:async';
import 'package:drive_me_application_v02/core/widgets/custom_button.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:drive_me_application_v02/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class VerificarCorreoView extends StatefulWidget {
  const VerificarCorreoView({super.key});

  @override
  State<VerificarCorreoView> createState() => _VerificarCorreoViewState();
}

class _VerificarCorreoViewState extends State<VerificarCorreoView> {
  int _cooldownSeconds = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    setState(() => _cooldownSeconds = 60);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds > 0) {
        setState(() => _cooldownSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _resendEmail() async {
    if (_cooldownSeconds > 0) return;
    final authVM = context.read<AuthViewModel>();
    final success = await authVM.resendVerificationEmail();
    if (mounted) {
      if (success) {
        _startCooldown();
        NotificationService().showToast(
          message: 'Se ha reenviado el enlace de verificación a tu correo.',
        );
      } else {
        NotificationService().showToast(
          message: authVM.errorMessage ?? 'Error al reenviar el correo.',
          isError: true,
        );
      }
    }
  }

  Future<void> _checkVerification() async {
    final authVM = context.read<AuthViewModel>();
    final isVerified = await authVM.reloadAndCheckEmailVerification();
    if (mounted) {
      if (isVerified) {
        NotificationService().showToast(
          message: '¡Correo verificado con éxito!',
        );
        if (authVM.isConductor) {
          context.go('/conductor/home');
        } else {
          context.go('/pasajero/home');
        }
      } else {
        NotificationService().showToast(
          message: 'Tu correo aún no aparece verificado. Por favor abre el enlace enviado a tu bandeja.',
          isError: true,
        );
      }
    }
  }

  Future<void> _signOut() async {
    final authVM = context.read<AuthViewModel>();
    await authVM.logout();
    if (mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final email = authVM.currentUsuario?.email ?? 'tu correo';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Verificación requerida', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black54),
            tooltip: 'Cerrar sesión',
            onPressed: _signOut,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mark_email_unread_outlined,
                    size: 72,
                    color: Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Verifica tu correo electrónico',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Hemos enviado un enlace de confirmación a:\n$email',
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.amber, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Por seguridad y requerimiento de la plataforma, debes verificar tu cuenta antes de solicitar o realizar viajes.',
                          style: TextStyle(fontSize: 12, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
                CustomButton(
                  text: 'Ya verifiqué mi correo',
                  isLoading: authVM.isLoading,
                  onPressed: _checkVerification,
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    side: BorderSide(
                      color: _cooldownSeconds > 0 ? Colors.grey.shade300 : Colors.deepPurple,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _cooldownSeconds > 0 ? null : _resendEmail,
                  icon: const Icon(Icons.refresh, size: 20),
                  label: Text(
                    _cooldownSeconds > 0
                        ? 'Reenviar en ${_cooldownSeconds}s'
                        : 'Reenviar correo de verificación',
                    style: TextStyle(
                      color: _cooldownSeconds > 0 ? Colors.grey : Colors.deepPurple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: _signOut,
                  child: const Text(
                    'Ingresar con otra cuenta',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
