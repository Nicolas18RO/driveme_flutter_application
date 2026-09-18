import 'package:drive_me_application_v02/core/constants/app_constants.dart';
import 'package:drive_me_application_v02/core/widgets/custom_button.dart';
import 'package:drive_me_application_v02/core/widgets/custom_text_field.dart';
import 'package:drive_me_application_v02/domain/entities/usuario.dart';
import 'package:drive_me_application_v02/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:drive_me_application_v02/services/notification_service.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _numeroDocumentoController = TextEditingController();

  // Campos específicos de taxi público
  final _vehicleModelController = TextEditingController();
  final _vehiclePlateController = TextEditingController();
  final _empresaTaxiController = TextEditingController();
  final _numeroMovilController = TextEditingController();

  String _tipoDocumento = 'Cédula de Ciudadanía (CC)';
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _aceptaTerminos = false;

  final List<String> _tiposDocumento = [
    'Cédula de Ciudadanía (CC)',
    'Cédula de Extranjería (CE)',
    'Permiso por Protección Temporal (PPT)',
  ];

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _numeroDocumentoController.dispose();
    _vehicleModelController.dispose();
    _vehiclePlateController.dispose();
    _empresaTaxiController.dispose();
    _numeroMovilController.dispose();
    super.dispose();
  }

  void _mostrarModalTerminos() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.gavel_rounded, color: Colors.deepPurple),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Términos y Tratamiento de Datos',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'POLÍTICA DE TRATAMIENTO DE DATOS PERSONALES\n(Ley Estatutaria 1581 de 2012 de la República de Colombia)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                SizedBox(height: 8),
                Text(
                  'DriveMe Ubaté recolecta y trata sus datos personales (nombre, teléfono, identificación, ubicación GPS en tiempo real y trayectos) exclusivamente con los siguientes fines:\n'
                  '1. Prestación, despacho y monitoreo del servicio de transporte público individual tipo taxi en la Villa de San Diego de Ubaté.\n'
                  '2. Verificación de identidad y seguridad de usuarios y conductores conforme a las directrices de la Superintendencia de Transporte.\n'
                  '3. Atención de peticiones, quejas y soporte ante incidentes en ruta.\n\n'
                  'Como titular de los datos, le asisten los derechos de conocer, actualizar, rectificar y suprimir su información personal mediante los canales de atención de la plataforma.',
                  style: TextStyle(fontSize: 12, color: Colors.black87, height: 1.4),
                ),
                Divider(height: 24),
                Text(
                  'TÉRMINOS Y CONDICIONES DEL SERVICIO\n(Decreto 1079 de 2015 - Ministerio de Transporte)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                SizedBox(height: 8),
                Text(
                  '• La flota vehicular afiliada a DriveMe está conformada exclusivamente por taxis amarillos debidamente homologados y vinculados a empresas de transporte público legalmente constituidas en el municipio de Ubaté.\n'
                  '• Todo conductor debe mantener vigentes su SOAT, Revisión Técnico-Mecánica, Licencia C1 y Tarjeta de Operación.\n'
                  '• Las tarifas aplicadas corresponden a la reglamentación municipal vigente en Ubaté en Pesos Colombianos (COP).',
                  style: TextStyle(fontSize: 12, color: Colors.black87, height: 1.4),
                ),
              ],
            ),
          ),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.deepPurple),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Entendido y Aceptar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_aceptaTerminos) {
      NotificationService().showToast(
        message: 'Debes aceptar los Términos y la Política de Tratamiento de Datos (Ley 1581 de 2012) para continuar.',
        isError: true,
      );
      return;
    }

    final authVM = context.read<AuthViewModel>();
    final isConductor = authVM.selectedRole == UserRole.conductor;

    final success = await authVM.register(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      nombre: _nombreController.text.trim(),
      telefono: _telefonoController.text.trim(),
      tipoDocumento: _tipoDocumento,
      numeroDocumento: _numeroDocumentoController.text.trim(),
      vehicleModel: isConductor ? _vehicleModelController.text.trim() : null,
      vehiclePlate: isConductor ? _vehiclePlateController.text.trim().toUpperCase() : null,
      vehicleColor: isConductor ? AppConstants.officialTaxiColor : null,
      empresaTaxi: isConductor ? _empresaTaxiController.text.trim() : null,
      numeroMovil: isConductor ? _numeroMovilController.text.trim() : null,
    );

    if (success && mounted) {
      context.go('/verificar-correo');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();
    final isConductor = authVM.selectedRole == UserRole.conductor;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => context.go('/login'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isConductor ? Colors.amber.shade100 : Colors.deepPurple.shade50,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isConductor ? Icons.local_taxi : Icons.person_pin_circle_outlined,
                        size: 18,
                        color: isConductor ? Colors.amber.shade900 : Colors.deepPurple,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isConductor ? 'REGISTRO CONDUCTOR DE TAXI' : 'REGISTRO DE PASAJERO',
                        style: TextStyle(
                          color: isConductor ? Colors.amber.shade900 : Colors.deepPurple,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Crea tu cuenta en DriveMe',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Servicio oficial de taxis para la Villa de San Diego de Ubaté',
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                ),
                const SizedBox(height: 22),

                if (authVM.isError && authVM.errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            authVM.errorMessage!,
                            style: const TextStyle(color: Colors.red, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Datos Personales y Documento
                const Text(
                  'Información Personal y de Identidad',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                ),
                const SizedBox(height: 12),

                CustomTextField(
                  controller: _nombreController,
                  label: 'Nombre completo',
                  hint: 'Ej: Pedro Nel Morales',
                  prefixIcon: Icons.person_outline,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'El nombre es requerido' : null,
                ),
                const SizedBox(height: 14),

                // Selector de Tipo de Documento
                DropdownButtonFormField<String>(
                  value: _tipoDocumento,
                  decoration: InputDecoration(
                    labelText: 'Tipo de Documento de Identidad',
                    prefixIcon: const Icon(Icons.badge_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  ),
                  items: _tiposDocumento.map((tipo) {
                    return DropdownMenuItem(
                      value: tipo,
                      child: Text(tipo, style: const TextStyle(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _tipoDocumento = val);
                  },
                ),
                const SizedBox(height: 14),

                CustomTextField(
                  controller: _numeroDocumentoController,
                  label: 'Número de Documento',
                  hint: 'Ej: 1070982341',
                  prefixIcon: Icons.numbers_outlined,
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      (v == null || v.trim().length < 5) ? 'Ingresa un documento válido' : null,
                ),
                const SizedBox(height: 14),

                CustomTextField(
                  controller: _telefonoController,
                  label: 'Teléfono de Contacto',
                  hint: '310 123 4567',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (v) =>
                      (v == null || v.trim().length < 7) ? 'El teléfono es requerido' : null,
                ),
                const SizedBox(height: 14),

                CustomTextField(
                  controller: _emailController,
                  label: 'Correo electrónico',
                  hint: 'usuario@correo.com',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'El correo es requerido';
                    if (!v.contains('@') || !v.contains('.')) return 'Correo inválido';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Contraseña
                CustomTextField(
                  controller: _passwordController,
                  label: 'Contraseña',
                  hint: 'Mínimo 6 caracteres',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.black45,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'La contraseña es requerida';
                    if (v.length < 6) return 'Mínimo 6 caracteres';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Confirmación de Contraseña
                CustomTextField(
                  controller: _confirmPasswordController,
                  label: 'Confirmar Contraseña',
                  hint: 'Repite tu contraseña',
                  prefixIcon: Icons.lock_reset_outlined,
                  obscureText: _obscureConfirmPassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.black45,
                    ),
                    onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Confirma tu contraseña';
                    if (v != _passwordController.text) return 'Las contraseñas no coinciden';
                    return null;
                  },
                ),

                // Datos exclusivos para Conductores de Taxi Amarillo
                if (isConductor) ...[
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Icon(Icons.local_taxi, color: Colors.amber.shade800),
                      const SizedBox(width: 8),
                      const Text(
                        'Datos del Taxi de Servicio Público',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, size: 18, color: Colors.black87),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Flota reglamentaria exclusiva: Taxi Oficial Amarillo de Ubaté',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  CustomTextField(
                    controller: _empresaTaxiController,
                    label: 'Empresa o Cooperativa de Taxi',
                    hint: 'Ej: Cootransubaté / Taxis Villa de Ubaté',
                    prefixIcon: Icons.business_outlined,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Ingresa la empresa afiliadora' : null,
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _vehiclePlateController,
                          label: 'Placa Pública',
                          hint: 'WDF-123',
                          prefixIcon: Icons.pin_outlined,
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'Placa requerida' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          controller: _numeroMovilController,
                          label: 'Número Móvil / Interno',
                          hint: 'Móvil 035',
                          prefixIcon: Icons.local_taxi_outlined,
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'Móvil requerido' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  CustomTextField(
                    controller: _vehicleModelController,
                    label: 'Marca / Línea del Vehículo',
                    hint: 'Ej: Hyundai Grand i10 / Renault Logan',
                    prefixIcon: Icons.directions_car_outlined,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Ingresa la línea del vehículo' : null,
                  ),
                ],

                const SizedBox(height: 20),

                // Checkbox y Términos de Protección de Datos (Ley 1581 de 2012)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _aceptaTerminos,
                      activeColor: isConductor ? Colors.amber.shade800 : Colors.deepPurple,
                      onChanged: (val) {
                        setState(() => _aceptaTerminos = val ?? false);
                      },
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.3),
                            children: [
                              const TextSpan(text: 'Acepto los '),
                              TextSpan(
                                text: 'Términos y Condiciones del Servicio',
                                style: TextStyle(
                                  color: isConductor ? Colors.amber.shade900 : Colors.deepPurple,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                                recognizer: TapGestureRecognizer()..onTap = _mostrarModalTerminos,
                              ),
                              const TextSpan(text: ' y la '),
                              TextSpan(
                                text: 'Política de Tratamiento de Datos Personales (Ley 1581 de 2012)',
                                style: TextStyle(
                                  color: isConductor ? Colors.amber.shade900 : Colors.deepPurple,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                                recognizer: TapGestureRecognizer()..onTap = _mostrarModalTerminos,
                              ),
                              const TextSpan(text: ' para el municipio de Ubaté.'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                CustomButton(
                  text: isConductor ? 'Registrar Taxi y Conductor' : 'Crear Cuenta de Pasajero',
                  isLoading: authVM.isLoading,
                  backgroundColor: isConductor ? Colors.amber.shade700 : Colors.deepPurple,
                  textColor: isConductor ? Colors.black87 : Colors.white,
                  onPressed: _submit,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey.shade300)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'o regístrate con',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      ),
                    ),
                    Expanded(child: Divider(color: Colors.grey.shade300)),
                  ],
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () async {
                    final router = GoRouter.of(context);
                    final isConductor = authVM.isConductor;
                    final success = await authVM.loginWithGoogle();
                    if (!mounted) return;
                    if (success) {
                      if (isConductor) {
                        router.go('/conductor/home');
                      } else {
                        router.go('/pasajero/home');
                      }
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'lib/Images/Google_Logo.png',
                        height: 22,
                        errorBuilder: (_, __, ___) => const Icon(Icons.g_mobiledata, color: Colors.red, size: 28),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Continuar con Google',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('¿Ya tienes cuenta? ', style: TextStyle(color: Colors.black54)),
                    GestureDetector(
                      onTap: () => context.go('/login'),
                      child: Text(
                        'Inicia sesión',
                        style: TextStyle(
                          color: isConductor ? Colors.amber.shade900 : Colors.deepPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
