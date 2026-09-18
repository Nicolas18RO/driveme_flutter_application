import 'package:drive_me_application_v02/core/di/injector.dart';
import 'package:drive_me_application_v02/core/widgets/custom_button.dart';
import 'package:drive_me_application_v02/domain/entities/contacto.dart';
import 'package:drive_me_application_v02/domain/repositories/usuario_repository.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:drive_me_application_v02/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class GestionContactosView extends StatefulWidget {
  const GestionContactosView({super.key});

  @override
  State<GestionContactosView> createState() => _GestionContactosViewState();
}

class _GestionContactosViewState extends State<GestionContactosView> {
  final UsuarioRepository _usuarioRepository = getIt<UsuarioRepository>();
  List<Contacto> _contactos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarContactos();
  }

  Future<void> _cargarContactos() async {
    final user = context.read<AuthViewModel>().currentUsuario;
    if (user == null) return;

    setState(() => _isLoading = true);
    final res = await _usuarioRepository.getContactos(user.uid);
    if (mounted) {
      setState(() {
        _isLoading = false;
        res.fold(
          (failure) => NotificationService().showToast(
            message: failure.message,
            isError: true,
          ),
          (list) => _contactos = list,
        );
      });
    }
  }

  void _mostrarDialogoNuevoContacto() {
    final nombreCtrl = TextEditingController();
    final telefonoCtrl = TextEditingController();
    String parentesco = 'Familiar';
    final formKey = GlobalKey<FormState>();

    final parentescos = ['Familiar', 'Amigo/a', 'Pareja', 'Trabajo', 'Otro'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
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
                        const Row(
                          children: [
                            Icon(Icons.person_add_alt_1, color: Colors.deepPurple, size: 26),
                            SizedBox(width: 10),
                            Text(
                              'Nuevo Contacto de Confianza',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(sheetCtx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Podrás compartir los datos del taxi, placa y ruta de tus viajes con esta persona.',
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: nombreCtrl,
                      decoration: InputDecoration(
                        labelText: 'Nombre Completo',
                        hintText: 'Ej. Mamá, Carlos Gómez',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa el nombre' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: telefonoCtrl,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: 'Número de Teléfono / Celular',
                        hintText: '3101234567',
                        prefixIcon: const Icon(Icons.phone_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Ingresa el teléfono';
                        if (v.trim().length < 10) return 'Ingresa un celular válido (10 dígitos)';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: parentesco,
                      decoration: InputDecoration(
                        labelText: 'Parentesco / Relación',
                        prefixIcon: const Icon(Icons.people_outline),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: parentescos
                          .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => parentesco = val);
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'Guardar Contacto',
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          final user = context.read<AuthViewModel>().currentUsuario;
                          if (user == null) return;

                          Navigator.pop(sheetCtx);
                          final nuevo = Contacto(
                            id: '',
                            nombre: nombreCtrl.text.trim(),
                            telefono: telefonoCtrl.text.trim(),
                            parentesco: parentesco,
                            fechaRegistro: DateTime.now(),
                          );

                          final res = await _usuarioRepository.addContacto(user.uid, nuevo);
                          res.fold(
                            (failure) => NotificationService().showToast(
                              message: failure.message,
                              isError: true,
                            ),
                            (c) {
                              NotificationService().showToast(
                                message: 'Contacto agregado exitosamente',
                                isError: false,
                              );
                              _cargarContactos();
                            },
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
      },
    );
  }

  Future<void> _eliminarContacto(Contacto contacto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Eliminar Contacto'),
        content: Text('¿Deseas eliminar a ${contacto.nombre} de tus contactos de confianza?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true && mounted) {
      final user = context.read<AuthViewModel>().currentUsuario;
      if (user == null) return;

      final res = await _usuarioRepository.deleteContacto(user.uid, contacto.id);
      res.fold(
        (failure) => NotificationService().showToast(
          message: failure.message,
          isError: true,
        ),
        (_) {
          NotificationService().showToast(
            message: 'Contacto eliminado',
            isError: false,
          );
          _cargarContactos();
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Contactos de Confianza',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.deepPurple))
          : _contactos.isEmpty
              ? _buildEmptyState()
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _contactos.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (ctx, i) {
                    final c = _contactos[i];
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          radius: 24,
                          backgroundColor: Colors.deepPurple.shade50,
                          child: const Icon(Icons.shield_outlined, color: Colors.deepPurple),
                        ),
                        title: Text(
                          c.nombre,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.phone, size: 14, color: Colors.black54),
                                const SizedBox(width: 4),
                                Text(c.telefono, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    c.parentesco,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.amber.shade900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          tooltip: 'Eliminar contacto',
                          onPressed: () => _eliminarContacto(c),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Agregar Contacto', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: _mostrarDialogoNuevoContacto,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.health_and_safety_outlined, size: 64, color: Colors.deepPurple),
            ),
            const SizedBox(height: 20),
            const Text(
              'Sin Contactos de Confianza',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 10),
            const Text(
              'Agrega a familiares o amigos para poder compartirles los datos de tu taxi, conductor y ubicación en vivo ante cualquier viaje en Ubaté.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.black54, height: 1.4),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Registrar Primer Contacto'),
              onPressed: _mostrarDialogoNuevoContacto,
            ),
          ],
        ),
      ),
    );
  }
}
