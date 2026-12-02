import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../datos/estado_app.dart';
import '../../../nucleo/componentes/tarjeta_app.dart';
import '../../../nucleo/servicios/documentos.dart';
import '../../../nucleo/tema/tema_app.dart';
import '../../../nucleo/utilidades/formateadores.dart';
import '../../../nucleo/utilidades/traducciones.dart';

class PantallaInscripcionExitosa extends StatelessWidget {
  const PantallaInscripcionExitosa({super.key, required this.folio});
  final String folio;

  @override
  Widget build(BuildContext context) {
    final ins = context.read<EstadoApp>().inscripcionPorFolio(folio);
    if (ins == null) {
      return Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => context.go('/alumno'),
            child: Text('Comprobante no encontrado. Volver'.tr),
          ),
        ),
      );
    }
    final t = ins.taller;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: IconButton(
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: ColoresApp.navy,
              side: const BorderSide(color: ColoresApp.line),
            ),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 17),
            onPressed: () => context.go('/alumno/actividades'),
          ),
        ),
        title: Text('Comprobante'.tr),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 12),
            Center(
              child: CircleAvatar(
                radius: 44,
                backgroundColor: ColoresApp.teal.withValues(alpha: 0.25),
                child: const CircleAvatar(
                  radius: 32,
                  backgroundColor: ColoresApp.teal,
                  child: Icon(Icons.check, color: Colors.white, size: 36),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '¡Inscripción exitosa!'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: ColoresApp.navy,
              ),
            ),
            Text(
              'Ya formas parte de {0}'.trp([t.nombre]),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            TarjetaApp(
              child: Column(
                children: [
                  _Fila('Nombre'.tr, ins.alumno.nombreCompleto),
                  _Fila('Matrícula'.tr, ins.alumno.numeroControl),
                  _Fila('talleres', t.nombre),
                  _Fila('Horario'.tr, t.horarioTexto.replaceAll(' | ', ' · ')),
                  _Fila('Lugar'.tr, t.lugar),
                  _Fila('Instructor'.tr, t.instructor.nombreCompleto),
                  _Fila(
                    'Fecha de inscripción'.tr,
                    fechaLarga(ins.fechaInscripcion),
                  ),
                  const Divider(height: 28),
                  Row(
                    children: [
                      QrImageView(
                        data: ins.folio,
                        size: 96,
                        padding: EdgeInsets.zero,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Folio de inscripción'.tr,
                              style: TextStyle(
                                color: Colors.black45,
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              ins.folio,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Presenta este código con tu instructor.'.tr,
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ColoresApp.teal.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.star, color: ColoresApp.teal),
                  SizedBox(width: 10),
                  Text(
                    'Cada paso cuenta. ¡Sigue sumando experiencias!'.tr,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => context.go('/alumno/actividades'),
              child: Text('Ver mis Talleres'.tr),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: const StadiumBorder(),
              ),
              onPressed: () => descargarPdfConfirmando(
                context,
                nombreDoc: 'Comprobante {0}'.trp([ins.folio]),
                generar: () => Documentos.comprobanteInscripcion(ins),
              ),
              icon: const Icon(Icons.download),
              label: Text('Descargar comprobante'.tr),
            ),
          ],
        ),
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(color: Colors.black45, fontSize: 12),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
      ],
    ),
  );
}