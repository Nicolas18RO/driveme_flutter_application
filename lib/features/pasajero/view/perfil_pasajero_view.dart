import 'package:drive_me_application_v02/core/widgets/custom_button.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:drive_me_application_v02/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class PerfilPasajeroView extends StatelessWidget {
  const PerfilPasajeroView({super.key});

  void _showEditProfileDialog(
    BuildContext context,
    String initialNombre,
    String initialTelefono, [
    String? initialTipoDoc,
    String? initialNumDoc,
  ]) {
    final nombreCtrl = TextEditingController(text: initialNombre);
    final telefonoCtrl = TextEditingController(text: initialTelefono);
    final numeroDocCtrl = TextEditingController(text: initialNumDoc ?? '');
    String tipoDoc = initialTipoDoc ?? 'Cédula de Ciudadanía (CC)';
    final formKey = GlobalKey<FormState>();

    final tiposDoc = [
      'Cédula de Ciudadanía (CC)',
      'Cédula de Extranjería (CE)',
      'Permiso por Protección Temporal (PPT)',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Editar Perfil',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(sheetContext),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nombreCtrl,
                      decoration: InputDecoration(
                        labelText: 'Nombre Completo',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa tu nombre' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: telefonoCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Teléfono de Contacto',
                        prefixIcon: const Icon(Icons.phone_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => (v == null || v.trim().length < 7) ? 'Ingresa un teléfono válido' : null,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: tiposDoc.contains(tipoDoc) ? tipoDoc : tiposDoc.first,
                      decoration: InputDecoration(
                        labelText: 'Tipo de Documento',
                        prefixIcon: const Icon(Icons.badge_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: tiposDoc
                          .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => tipoDoc = val);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: numeroDocCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Número de Identificación',
                        hintText: 'Ej. 1070123456',
                        prefixIcon: const Icon(Icons.pin_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa el número de documento' : null,
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'Guardar Cambios',
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          Navigator.pop(sheetContext);
                          final success = await context.read<AuthViewModel>().updateProfile(
                                nombre: nombreCtrl.text.trim(),
                                telefono: telefonoCtrl.text.trim(),
                                tipoDocumento: tipoDoc,
                                numeroDocumento: numeroDocCtrl.text.trim(),
                              );
                          if (context.mounted) {
                            NotificationService().showToast(
                              message: success ? 'Perfil actualizado correctamente' : 'Error al actualizar perfil',
                              isError: !success,
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }


  void _showPhotoPickerOptions(BuildContext context, AuthViewModel authVM) {
    final user = authVM.currentUsuario;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Foto de Perfil',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(sheetContext),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.deepPurple.shade50,
                    child: const Icon(Icons.camera_alt_outlined, color: Colors.deepPurple),
                  ),
                  title: const Text('Tomar Foto con Cámara', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Capturar selfie o foto de identificación'),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final name = Uri.encodeComponent(user?.displayName ?? 'Pasajero');
                    final photoUrl = 'https://ui-avatars.com/api/?name=$name&background=5E35B1&color=fff&size=300&bold=true';
                    final ok = await authVM.updateProfilePhoto(photoUrl);
                    if (context.mounted) {
                      NotificationService().showToast(
                        message: ok ? 'Foto de perfil actualizada con éxito' : 'Error al actualizar foto',
                        isError: !ok,
                      );
                    }
                  },
                ),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade50,
                    child: const Icon(Icons.photo_library_outlined, color: Colors.blue),
                  ),
                  title: const Text('Elegir de la Galería', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Cargar imagen desde el almacenamiento'),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final name = Uri.encodeComponent(user?.displayName ?? 'Pasajero');
                    final photoUrl = 'https://ui-avatars.com/api/?name=$name&background=4527A0&color=fff&size=300&bold=true';
                    final ok = await authVM.updateProfilePhoto(photoUrl);
                    if (context.mounted) {
                      NotificationService().showToast(
                        message: ok ? 'Foto cargada desde galería con éxito' : 'Error al actualizar foto',
                        isError: !ok,
                      );
                    }
                  },
                ),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.teal.shade50,
                    child: const Icon(Icons.link_outlined, color: Colors.teal),
                  ),
                  title: const Text('Vincular Enlace Web', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Ingresar URL directa de la foto'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showUrlInputDialog(context, authVM);
                  },
                ),
                if (user?.photoUrl != null && user!.photoUrl!.isNotEmpty)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.red.shade50,
                      child: const Icon(Icons.delete_outline, color: Colors.red),
                    ),
                    title: const Text('Eliminar Foto', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Restaurar icono predeterminado'),
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      final ok = await authVM.updateProfilePhoto('');
                      if (context.mounted) {
                        NotificationService().showToast(
                          message: ok ? 'Foto de perfil eliminada' : 'Error al eliminar foto',
                          isError: !ok,
                        );
                      }
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showUrlInputDialog(BuildContext context, AuthViewModel authVM) {
    final urlCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text('Ingresar URL de Foto'),
        content: TextField(
          controller: urlCtrl,
          decoration: const InputDecoration(
            hintText: 'https://ejemplo.com/mifoto.jpg',
            prefixIcon: Icon(Icons.link),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final url = urlCtrl.text.trim();
              if (url.isNotEmpty) {
                Navigator.pop(dCtx);
                final ok = await authVM.updateProfilePhoto(url);
                if (context.mounted) {
                  NotificationService().showToast(
                    message: ok ? 'Foto actualizada' : 'Error al actualizar foto',
                    isError: !ok,
                  );
                }
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final user = authVM.currentUsuario;
    final isEmailVerified = authVM.isEmailVerified;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Mi Perfil', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.deepPurple),
            tooltip: 'Editar datos',
            onPressed: () => _showEditProfileDialog(
              context,
              user?.displayName ?? '',
              user?.telefono ?? '',
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar con selector exclusivo de foto
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  InkWell(
                    onTap: () => _showPhotoPickerOptions(context, authVM),
                    borderRadius: BorderRadius.circular(50),
                    child: CircleAvatar(
                      radius: 48,
                      backgroundColor: Colors.deepPurple.shade100,
                      backgroundImage: (user?.photoUrl != null && user!.photoUrl!.isNotEmpty)
                          ? NetworkImage(user.photoUrl!)
                          : null,
                      child: (user?.photoUrl == null || user!.photoUrl!.isEmpty)
                          ? const Icon(Icons.person, size: 52, color: Colors.deepPurple)
                          : null,
                    ),
                  ),
                  InkWell(
                    onTap: () => _showPhotoPickerOptions(context, authVM),
                    borderRadius: BorderRadius.circular(20),
                    child: const CircleAvatar(
                      radius: 17,
                      backgroundColor: Colors.deepPurple,
                      child: Icon(Icons.camera_alt, size: 17, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                user?.displayName ?? 'Usuario Pasajero',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                user?.email ?? '',
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 12),

              // Badges de Rol y Verificación
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'ROL: PASAJERO',
                      style: TextStyle(
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isEmailVerified ? Colors.green.shade50 : Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isEmailVerified ? Colors.green.shade200 : Colors.amber.shade200,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isEmailVerified ? Icons.verified : Icons.warning_amber_rounded,
                          size: 14,
                          color: isEmailVerified ? Colors.green.shade700 : Colors.amber.shade800,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isEmailVerified ? 'Correo Verificado' : 'Correo No Verificado',
                          style: TextStyle(
                            color: isEmailVerified ? Colors.green.shade800 : Colors.amber.shade900,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Métricas rápidas
              const Row(
                children: [
                  Expanded(
                    child: _ProfileStatCard(
                      icon: Icons.star,
                      iconColor: Colors.amber,
                      label: 'Calificación',
                      value: '5.0',
                    ),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: _ProfileStatCard(
                      icon: Icons.local_taxi,
                      iconColor: Colors.deepPurple,
                      label: 'Viajes Realizados',
                      value: '14',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Información de contacto y legal
              _InfoTile(
                icon: Icons.phone_outlined,
                title: 'Teléfono',
                subtitle: user?.telefono ?? 'No especificado',
                trailing: IconButton(
                  icon: const Icon(Icons.edit, size: 18, color: Colors.deepPurple),
                  onPressed: () => _showEditProfileDialog(
                    context,
                    user?.displayName ?? '',
                    user?.telefono ?? '',
                    user?.tipoDocumento,
                    user?.numeroDocumento,
                  ),
                ),
              ),
              _InfoTile(
                icon: Icons.badge_outlined,
                title: 'Documento de Identidad',
                subtitle: (user?.numeroDocumento?.isNotEmpty ?? false)
                    ? '${user?.tipoDocumento ?? 'CC'}: ${user!.numeroDocumento}'
                    : 'Sin registrar (Toca para agregar)',
                trailing: IconButton(
                  icon: const Icon(Icons.edit, size: 18, color: Colors.deepPurple),
                  onPressed: () => _showEditProfileDialog(
                    context,
                    user?.displayName ?? '',
                    user?.telefono ?? '',
                    user?.tipoDocumento,
                    user?.numeroDocumento,
                  ),
                ),
              ),
              // Módulo de Contactos de Confianza
              _InfoTile(
                icon: Icons.security_outlined,
                title: 'Contactos de Confianza',
                subtitle: 'Gestiona familiares y contactos de emergencia para tus viajes',
                trailing: IconButton(
                  icon: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.deepPurple),
                  onPressed: () => context.push('/pasajero/contactos'),
                ),
              ),
              const _InfoTile(
                icon: Icons.location_on_outlined,
                title: 'Municipio de Cobertura',
                subtitle: 'Villa de San Diego de Ubaté, Cundinamarca',
              ),
              const _InfoTile(
                icon: Icons.verified_user_outlined,
                title: 'Protección de Datos Personales',
                subtitle: 'Aceptado • Conforme a Ley 1581 de 2012',
              ),
              const SizedBox(height: 20),

              // Botón para editar datos personales explícito
              OutlinedButton.icon(
                icon: const Icon(Icons.edit, size: 18, color: Colors.deepPurple),
                label: const Text('Editar Datos Personales', style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  side: const BorderSide(color: Colors.deepPurple),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => _showEditProfileDialog(
                  context,
                  user?.displayName ?? '',
                  user?.telefono ?? '',
                  user?.tipoDocumento,
                  user?.numeroDocumento,
                ),
              ),

              const SizedBox(height: 14),

              CustomButton(
                text: 'Cerrar Sesión',
                backgroundColor: Colors.red.shade50,
                textColor: Colors.red.shade700,
                icon: Icons.logout,
                onPressed: () async {
                  await authVM.logout();
                  if (context.mounted) {
                    context.go('/select-role');
                  }
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'DriveMe v1.0 • Villa de San Diego de Ubaté',
                style: TextStyle(color: Colors.black38, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _ProfileStatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 26),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: Colors.grey.shade100,
        child: Icon(icon, color: Colors.black54, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 13)),
      trailing: trailing,
    );
  }
}
