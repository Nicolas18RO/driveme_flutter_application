import 'package:drive_me_application_v02/core/widgets/custom_button.dart';
import 'package:drive_me_application_v02/services/notification_service.dart';
import 'package:flutter/material.dart';

class GestionDocumentosView extends StatefulWidget {
  const GestionDocumentosView({super.key});

  @override
  State<GestionDocumentosView> createState() => _GestionDocumentosViewState();
}

class _GestionDocumentosViewState extends State<GestionDocumentosView> {
  final List<_DocItem> _documentos = [
    _DocItem(
      titulo: 'SOAT (Seguro Obligatorio)',
      entidad: 'Seguros del Estado - Póliza #4489201',
      vencimiento: '15 de Diciembre de 2026',
      estado: _DocEstado.aprobado,
      icono: Icons.verified_user_outlined,
    ),
    _DocItem(
      titulo: 'Revisión Técnico-Mecánica',
      entidad: 'CDA Provincia de Ubaté - Cert #89211',
      vencimiento: '28 de Noviembre de 2026',
      estado: _DocEstado.aprobado,
      icono: Icons.build_circle_outlined,
    ),
    _DocItem(
      titulo: 'Licencia de Conducción',
      entidad: 'Ministerio de Transporte - Categoría C1',
      vencimiento: '10 de Marzo de 2029',
      estado: _DocEstado.aprobado,
      icono: Icons.credit_card_outlined,
    ),
    _DocItem(
      titulo: 'Tarjeta de Operación Municipal',
      entidad: 'Alcaldía Municipal de Ubaté - Transporte',
      vencimiento: '05 de Octubre de 2026',
      estado: _DocEstado.enRevision,
      icono: Icons.local_taxi_outlined,
    ),
  ];

  void _simularSubida(int index) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Actualizar ${_documentos[index].titulo}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Adjunta una foto legible o PDF del documento emitido por la entidad oficial correspondiente en Colombia.',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.amber.shade200, style: BorderStyle.solid),
                ),
                child: Column(
                  children: [
                    Icon(Icons.cloud_upload_outlined, size: 40, color: Colors.amber.shade800),
                    const SizedBox(height: 8),
                    const Text('Toca para seleccionar archivo (PDF/JPG)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const Text('Tamaño máximo: 5 MB', style: TextStyle(color: Colors.black45, fontSize: 11)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Enviar para Validación',
                backgroundColor: Colors.amber.shade700,
                onPressed: () {
                  Navigator.pop(ctx);
                  setState(() {
                    _documentos[index].estado = _DocEstado.enRevision;
                  });
                  NotificationService().showToast(
                    message: 'Documento subido y en proceso de revisión institucional.',
                    isError: false,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Documentos del Conductor', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            // Banner de Estado Institucional
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Color(0xFFC8E6C9),
                    child: Icon(Icons.shield_outlined, color: Color(0xFF2E7D32)),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Habilitado para Prestar Servicio',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.green),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Tus documentos esenciales se encuentran al día conforme a la reglamentación municipal de Ubaté.',
                          style: TextStyle(fontSize: 12, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Documentos Reglamentarios',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            ...List.generate(_documentos.length, (i) {
              final doc = _documentos[i];
              return _DocumentCard(
                item: doc,
                onTapSubir: () => _simularSubida(i),
              );
            }),

            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.gavel_outlined, size: 18, color: Colors.black54),
                      SizedBox(width: 8),
                      Text(
                        'Marco Normativo Decreto 1079 de 2015',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Garantía de cumplimiento legal y trazabilidad documental exigida a los vehículos y conductores de servicio público individual de pasajeros en la Villa de San Diego de Ubaté.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _DocEstado { aprobado, enRevision, vencido }

class _DocItem {
  final String titulo;
  final String entidad;
  final String vencimiento;
  _DocEstado estado;
  final IconData icono;

  _DocItem({
    required this.titulo,
    required this.entidad,
    required this.vencimiento,
    required this.estado,
    required this.icono,
  });
}

class _DocumentCard extends StatelessWidget {
  final _DocItem item;
  final VoidCallback onTapSubir;

  const _DocumentCard({required this.item, required this.onTapSubir});

  @override
  Widget build(BuildContext context) {
    Color badgeBg;
    Color badgeText;
    String badgeLabel;
    IconData badgeIcon;

    switch (item.estado) {
      case _DocEstado.aprobado:
        badgeBg = Colors.green.shade50;
        badgeText = Colors.green.shade800;
        badgeLabel = 'Vigente';
        badgeIcon = Icons.check_circle;
        break;
      case _DocEstado.enRevision:
        badgeBg = Colors.amber.shade50;
        badgeText = Colors.amber.shade900;
        badgeLabel = 'En Revisión';
        badgeIcon = Icons.schedule;
        break;
      case _DocEstado.vencido:
        badgeBg = Colors.red.shade50;
        badgeText = Colors.red.shade800;
        badgeLabel = 'Vencido';
        badgeIcon = Icons.error_outline;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.amber.shade50,
                child: Icon(item.icono, color: Colors.amber.shade800, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.titulo,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.entidad,
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(badgeIcon, size: 12, color: badgeText),
                    const SizedBox(width: 4),
                    Text(
                      badgeLabel,
                      style: TextStyle(
                        color: badgeText,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Vence: ${item.vencimiento}',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              TextButton.icon(
                onPressed: onTapSubir,
                icon: const Icon(Icons.upload_file, size: 16),
                label: const Text('Actualizar', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.amber.shade800,
                  minimumSize: const Size(80, 48),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
