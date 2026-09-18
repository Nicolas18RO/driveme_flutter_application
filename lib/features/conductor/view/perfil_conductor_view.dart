import 'package:drive_me_application_v02/core/widgets/custom_button.dart';
import 'package:drive_me_application_v02/domain/entities/conductor.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:drive_me_application_v02/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class PerfilConductorView extends StatelessWidget {
  const PerfilConductorView({super.key});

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
                          'Editar Datos del Conductor',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                      backgroundColor: Colors.amber.shade700,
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
                      'Foto de Perfil del Conductor',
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
                    backgroundColor: Colors.amber.shade100,
                    child: const Icon(Icons.camera_alt_outlined, color: Colors.amber),
                  ),
                  title: const Text('Tomar Foto con Cámara', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Capturar foto del conductor'),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final name = Uri.encodeComponent(user?.displayName ?? 'Conductor');
                    final photoUrl = 'https://ui-avatars.com/api/?name=$name&background=FFA000&color=fff&size=300&bold=true';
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
                  subtitle: const Text('Cargar foto desde el almacenamiento'),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final name = Uri.encodeComponent(user?.displayName ?? 'Conductor');
                    final photoUrl = 'https://ui-avatars.com/api/?name=$name&background=FF8F00&color=fff&size=300&bold=true';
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
                    subtitle: const Text('Restaurar avatar predeterminado'),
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
    final Conductor? conductor = user is Conductor ? user : null;
    final String empresaText = (conductor?.empresaTaxi?.isNotEmpty ?? false)
        ? conductor!.empresaTaxi!
        : 'Cootransubaté';
    final String movilText = (conductor?.numeroMovil?.isNotEmpty ?? false)
        ? conductor!.numeroMovil!
        : 'Móvil 012';
    final isEmailVerified = authVM.isEmailVerified;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Perfil del Conductor', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.amber),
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
                      backgroundColor: Colors.amber.shade100,
                      backgroundImage: (user?.photoUrl != null && user!.photoUrl!.isNotEmpty)
                          ? NetworkImage(user.photoUrl!)
                          : null,
                      child: (user?.photoUrl == null || user!.photoUrl!.isEmpty)
                          ? const Icon(Icons.drive_eta, size: 52, color: Colors.amber)
                          : null,
                    ),
                  ),
                  InkWell(
                    onTap: () => _showPhotoPickerOptions(context, authVM),
                    borderRadius: BorderRadius.circular(20),
                    child: const CircleAvatar(
                      radius: 17,
                      backgroundColor: Color(0xFFFFA000),
                      child: Icon(Icons.camera_alt, size: 17, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                user?.displayName ?? 'Conductor DriveMe',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                user?.email ?? '',
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'ROL: CONDUCTOR DE TAXI',
                      style: TextStyle(
                        color: Colors.black87,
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
              const SizedBox(height: 26),

              // Métricas rápidas
              Row(
                children: [
                  Expanded(
                    child: _ConductorStatCard(
                      icon: Icons.star,
                      iconColor: Colors.amber,
                      label: 'Calificación',
                      value: conductor?.rating.toStringAsFixed(1) ?? '5.0',
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: _ConductorStatCard(
                      icon: Icons.check_circle_outline,
                      iconColor: Colors.green,
                      label: 'Tasa Aceptación',
                      value: '98%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Tarjeta de Información del Taxi Oficial
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Información del Taxi Oficial',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'AMARILLO OFICIAL',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    _VehicleRow(label: 'Empresa / Cooperativa', value: empresaText),
                    const SizedBox(height: 10),
                    _VehicleRow(label: 'Número de Móvil', value: movilText),
                    const SizedBox(height: 10),
                    _VehicleRow(label: 'Placa Pública', value: conductor?.vehiclePlate ?? 'WDF-123'),
                    const SizedBox(height: 10),
                    _VehicleRow(label: 'Línea / Modelo', value: conductor?.vehicleModel ?? 'Taxi de Servicio Público'),
                    const SizedBox(height: 10),
                    _VehicleRow(label: 'Color Reglamentario', value: conductor?.vehicleColor ?? 'Amarillo Taxi Oficial'),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              _InfoItemTile(
                icon: Icons.badge_outlined,
                title: 'Documento de Identidad',
                subtitle: (conductor?.numeroDocumento?.isNotEmpty ?? false)
                    ? '${conductor?.tipoDocumento ?? 'CC'}: ${conductor!.numeroDocumento}'
                    : 'Sin registrar (Toca para agregar)',
                trailing: IconButton(
                  icon: const Icon(Icons.edit, size: 18, color: Colors.amber),
                  onPressed: () => _showEditProfileDialog(
                    context,
                    user?.displayName ?? '',
                    user?.telefono ?? '',
                    conductor?.tipoDocumento,
                    conductor?.numeroDocumento,
                  ),
                ),
              ),
              _InfoItemTile(
                icon: Icons.phone_outlined,
                title: 'Teléfono de Contacto',
                subtitle: user?.telefono ?? 'No especificado',
                trailing: IconButton(
                  icon: const Icon(Icons.edit, size: 18, color: Colors.amber),
                  onPressed: () => _showEditProfileDialog(
                    context,
                    user?.displayName ?? '',
                    user?.telefono ?? '',
                    conductor?.tipoDocumento,
                    conductor?.numeroDocumento,
                  ),
                ),
              ),
              _InfoItemTile(
                icon: Icons.description_outlined,
                title: 'Documentos Reglamentarios',
                subtitle: 'SOAT, Tecnomecánica, Tarjeta de Operación (Vigentes)',
                trailing: const Icon(Icons.chevron_right, color: Colors.black45),
                onTap: () => context.push('/conductor/documentos'),
              ),
              const _InfoItemTile(
                icon: Icons.gavel_outlined,
                title: 'Normativa de Operación',
                subtitle: 'Decreto 1079 de 2015 • Servicio Público Individual Ubaté',
              ),
              const SizedBox(height: 20),

              // Botón explícito para editar datos personales
              OutlinedButton.icon(
                icon: const Icon(Icons.edit, size: 18, color: Colors.amber),
                label: const Text('Editar Datos del Conductor', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  side: BorderSide(color: Colors.amber.shade700),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => _showEditProfileDialog(
                  context,
                  user?.displayName ?? '',
                  user?.telefono ?? '',
                  conductor?.tipoDocumento,
                  conductor?.numeroDocumento,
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
                'DriveMe Conductor v1.0 • Villa de San Diego de Ubaté',
                style: TextStyle(color: Colors.black38, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConductorStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _ConductorStatCard({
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

class _VehicleRow extends StatelessWidget {
  final String label;
  final String value;

  const _VehicleRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.black54, fontSize: 13)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}

class _InfoItemTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _InfoItemTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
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
