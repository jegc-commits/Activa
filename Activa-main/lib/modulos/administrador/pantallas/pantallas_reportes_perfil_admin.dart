import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../modelos/enums.dart';
import '../../../nucleo/componentes/avatar_activa.dart';
import '../../../nucleo/componentes/avisos.dart';
import '../../../nucleo/componentes/dialogo_confirmar.dart';
import '../../../nucleo/componentes/tarjeta_app.dart';
import '../../../nucleo/servicios/documentos.dart';
import '../../../nucleo/tema/tema_app.dart';
import '../../../nucleo/utilidades/formateadores.dart';
import '../../../datos/estado_app.dart';
import '../../../datos/constantes_app.dart';
import 'pantallas_seguimiento_admin.dart';
import '../../../nucleo/utilidades/traducciones.dart';

class PantallaReportes extends StatefulWidget {
  const PantallaReportes({super.key});

  @override
  State<PantallaReportes> createState() => _EstadoReportes();
}

class _EstadoReportes extends State<PantallaReportes> {
  int _vista = 0; // 0 resumen, 1 alumnos, 2 instructores, 3 encuestas

  // genera el archivo real (PDF, Word o Excel) y lo descarga
  Future<void> _export(BuildContext context, String formato) async {
    final s = context.read<EstadoApp>();
    final m = ScaffoldMessenger.of(context);
    try {
      await Documentos.exportarReporte(formato, s);
      s.registrarReporte('Inscripciones por Taller'.tr, formato);
      m.showSnackBar(
        avisoSnack(
          content: Text('Reporte {0} generado'.trp([formato])),
          tipo: TipoToast.exito,
        ),
      );
    } catch (e) {
      debugPrint('Error al generar reporte {0}: {1}'.trp([formato, e]));
      m.showSnackBar(
        avisoSnack(
          content: Text('No se pudo generar el reporte: {0}'.trp([e])),
          tipo: TipoToast.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<EstadoApp>();
    final talleres = s.talleres;
    final maxV = talleres.fold<int>(
      1,
      (m, t) => t.inscritos > m ? t.inscritos : m,
    );
    final alumnos = s.todosAlumnos;
    final conSesiones = alumnos.where((a) => s.sesionesAlumno(a) > 0).length;
    final pct = alumnos.isEmpty ? 0.0 : conSesiones / alumnos.length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Reportes'.tr,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: ColoresApp.navy,
            ),
          ),
          Text(
            'Resumen del ciclo {0}'.trp([periodoActual]),
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (i, nombre) in [
                  'Resumen'.tr,
                  'Alumnos'.tr,
                  'Instructores'.tr,
                  'Encuestas'.tr,
                ].indexed)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(nombre),
                      selected: _vista == i,
                      onSelected: (_) => setState(() => _vista = i),
                    ),
                  ),
              ],
            ),
          ),
          if (s.solicitudesPendientes > 0) ...[
            const SizedBox(height: 12),
            TarjetaApp(
              onTap: () => context.push('/admin/solicitudes'),
              child: Row(
                children: [
                  const Icon(
                    Icons.mark_email_unread_rounded,
                    color: ColoresApp.warning,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '{0} solicitud(es) de instructores pendientes'.trp([s.solicitudesPendientes]),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.black38),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (_vista == 0) ...[
            TarjetaApp(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Inscripciones por taller'.tr,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 170,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        for (final t in talleres)
                          Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '${t.inscritos}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                width: 26,
                                height: 110 * t.inscritos / maxV + 4,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  gradient: const LinearGradient(
                                    colors: [
                                      ColoresApp.primary,
                                      ColoresApp.teal,
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                t.nombre.split(' ').first,
                                style: const TextStyle(fontSize: 10),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TarjetaApp(
              child: Row(
                children: [
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: pct,
                            strokeWidth: 8,
                            backgroundColor: ColoresApp.background,
                            color: ColoresApp.teal,
                          ),
                        ),
                        Text(
                          '${(pct * 100).round()} %',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Alumnos con sesiones'.tr,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '{0} de {1} alumnos ya tienen sesiones registradas.'.trp([conSesiones, alumnos.length]),
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // botones de exportar: PDF, Word y Excel
            Row(
              children: [
                for (final (f, ic) in [
                  ('PDF', Icons.picture_as_pdf_rounded),
                  ('Word', Icons.description_rounded),
                  ('Excel'.tr, Icons.table_chart_rounded),
                ]) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () => _export(context, f),
                      icon: Icon(ic, size: 18),
                      label: Text(f),
                    ),
                  ),
                  if (f != 'Excel') const SizedBox(width: 8),
                ],
              ],
            ),
            if (s.reportes.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Reportes generados'.tr,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.navy,
                ),
              ),
              const SizedBox(height: 10),
              for (final r in s.reportes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TarjetaApp(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.description,
                          color: ColoresApp.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${r.tipo} · ${r.formato}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          fechaLarga(r.fecha),
                          style: const TextStyle(
                            color: Colors.black45,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ], // <- cierra el if (_vista == 0)
          if (_vista == 1) const VistaAlumnosAdmin(),
          if (_vista == 2) const VistaInstructoresAdmin(),
          if (_vista == 3) const VistaEncuestasAdmin(),
        ],
      ),
    );
  }
}

class PantallaPerfilAdmin extends StatelessWidget {
  const PantallaPerfilAdmin({super.key});

  Widget _item(IconData icon, String label, VoidCallback onTap) => ListTile(
    leading: CircleAvatar(
      backgroundColor: ColoresApp.background,
      child: Icon(icon, color: ColoresApp.primary, size: 20),
    ),
    title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    trailing: const Icon(Icons.chevron_right, color: Colors.black38),
    onTap: onTap,
  );

  Future<void> _borrarTodo(BuildContext context) async {
    final ok = await confirmarAccion(
      context,
      titulo: '¿Borrar todos los datos?'.tr,
      mensaje:
          'Esto elimina de verdad TODO en la nube (Supabase): talleres, instructores, alumnos, inscripciones, chats, avisos, encuestas y reportes. Solo se conservan las cuentas de administrador y el catálogo (categorías/especialidades). No se puede deshacer.'.tr,
      textoConfirmar: 'Sí, borrar todo'.tr,
      icono: Icons.delete_forever_rounded,
      peligro: true,
    );
    if (!ok || !context.mounted) return;
    final msg = ScaffoldMessenger.of(context);
    final error = await context.read<EstadoApp>().borrarTodoParaLimpiar();
    if (error != null) {
      msg.showSnackBar(avisoSnack(content: Text(error), tipo: TipoToast.error));
      return;
    }
    msg.showSnackBar(
      avisoSnack(
        content: Text('Listo: ya quedó todo limpio.'.tr),
        tipo: TipoToast.exito,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = context.watch<EstadoApp>().admin;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 12),
          const Center(
            child: AvatarActiva(
              rol: Rol.admin,
              iniciales: 'CP',
              radio: 46,
              borde: true,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Coordinación de Talleres y Clubes'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: ColoresApp.navy,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              Chip(label: Text(a.cargo)),
              const Chip(label: Text('UTNG')),
            ],
          ),
          const SizedBox(height: 16),
          TarjetaApp(
            padding: EdgeInsets.zero,
            child: Column(
              children: ListTile.divideTiles(
                context: context,
                tiles: [
                  _item(
                    Icons.mark_email_unread_rounded,
                    'Solicitudes de instructores'.tr,
                    () => context.push('/admin/solicitudes'),
                  ),
                  _item(
                    Icons.forum_rounded,
                    'Chats grupales'.tr,
                    () => context.push('/chats'),
                  ),
                  _item(
                    Icons.person,
                    'Instructores'.tr,
                    () => context.push('/admin/instructores'),
                  ),
                  _item(
                    Icons.admin_panel_settings_rounded,
                    'Administradores'.tr,
                    () => context.push('/admin/administradores'),
                  ),
                  _item(
                    Icons.calendar_today,
                    'Periodo escolar'.tr,
                    () => context.push('/admin/periodo'),
                  ),
                  _item(
                    Icons.notifications,
                    'Avisos generales'.tr,
                    () => context.push('/admin/avisos'),
                  ),
                  _item(
                    Icons.school_outlined,
                    'Especialidades'.tr,
                    () => context.push('/admin/especialidades'),
                  ),
                  _item(
                    Icons.category_outlined,
                    'Categorías de talleres'.tr,
                    () => context.push('/admin/categorias'),
                  ),
                  _item(
                    Icons.edit,
                    'Editar perfil'.tr,
                    () => context.push('/perfil/editar'),
                  ),
                  _item(
                    Icons.menu_book_rounded,
                    'Manual de usuario'.tr,
                    () => context.push('/admin/manual'),
                  ),
                  _item(
                    Icons.settings,
                    'Configuración'.tr,
                    () => context.push('/perfil/configuracion'),
                  ),
                  _item(
                    Icons.delete_forever_rounded,
                    'Borrar todos los datos (dejar limpia)'.tr,
                    () => _borrarTodo(context),
                  ),
                ],
              ).toList(),
            ),
          ),
          TextButton(
            onPressed: () => cerrarSesionConfirmando(context),
            child: Text(
              'Cerrar sesión'.tr,
              style: TextStyle(color: ColoresApp.danger),
            ),
          ),
        ],
      ),
    );
  }
}