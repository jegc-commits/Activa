import '../../../nucleo/componentes/avatar_activa.dart';
import '../../../modelos/enums.dart';
import '../../alumno/componentes/miniatura_taller.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../nucleo/tema/tema_app.dart';
import '../../../nucleo/componentes/tarjeta_app.dart';
import '../../../nucleo/componentes/tarjeta_estadistica.dart';
import '../../../datos/estado_app.dart';
import '../../../datos/constantes_app.dart';
import '../../../nucleo/utilidades/traducciones.dart';

class PantallaInicioAdmin extends StatelessWidget {
  const PantallaInicioAdmin({super.key});

  Widget _action(IconData icon, String label, VoidCallback onTap) => Expanded(
    child: TarjetaApp(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        children: [
          Icon(icon, color: ColoresApp.primary),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = context.watch<EstadoApp>();
    final casi = s.talleres
        .where((t) => t.activo && t.hayCupo && t.cuposDisponibles <= 3)
        .toList();
    final activos = s.talleres.where((t) => t.activo).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Panel de Administración'.tr,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: ColoresApp.navy,
                      ),
                    ),
                    Text(
                      'Ciclo {0}'.trp([periodoActual]),
                      style: TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => context.go('/admin/perfil'),
                child: const AvatarActiva(rol: Rol.admin, iniciales: 'CP', radio: 24),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TarjetaEstadistica(
                  Icons.groups,
                  '${s.todosAlumnos.length}',
                  'Estudiantes'.tr,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TarjetaEstadistica(
                  Icons.star,
                  '${s.talleres.length}',
                  'Talleres'.tr,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TarjetaEstadistica(
                  Icons.check_circle,
                  '${s.totalInscripciones}',
                  'Inscripciones'.tr,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TarjetaEstadistica(
                  Icons.event_seat,
                  '${s.totalCupos}',
                  'Cupos disp.'.tr,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _action(
                Icons.add,
                'Nuevo taller'.tr,
                () => context.push('/admin/taller/nuevo'),
              ),
              const SizedBox(width: 10),
              _action(
                Icons.person_add,
                'Instructores'.tr,
                () => context.push('/admin/instructores'),
              ),
              const SizedBox(width: 10),
              _action(
                Icons.bar_chart,
                'Reportes'.tr,
                () => context.go('/admin/reportes'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _action(
                Icons.groups,
                'Alumnos'.tr,
                () => context.go('/admin/alumnos'),
              ),
              const SizedBox(width: 10),
              _action(
                Icons.admin_panel_settings_rounded,
                'Administradores'.tr,
                () => context.push('/admin/administradores'),
              ),
            ],
          ),
          if (casi.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'Por revisar'.tr,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: ColoresApp.navy,
              ),
            ),
            const SizedBox(height: 10),
            TarjetaApp(
              onTap: () => context.go('/admin/talleres'),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: ColoresApp.danger.withValues(alpha: 0.15),
                    child: const Icon(Icons.star, color: ColoresApp.danger),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Talleres casi llenos'.tr,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Con 3 cupos o menos'.tr,
                          style: TextStyle(color: Colors.black54, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${casi.length}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            'Talleres activos'.tr,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: ColoresApp.navy,
            ),
          ),
          const SizedBox(height: 10),
          for (final t in activos)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TarjetaApp(
                onTap: () => context.push('/admin/taller/${t.id}/editar'),
                child: Row(
                  children: [
                    MiniaturaTaller(t, size: 46),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  t.nombre,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                '${t.inscritos} / ${t.cupoMaximo}',
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: t.inscritos / t.cupoMaximo,
                              minHeight: 7,
                              backgroundColor: ColoresApp.background,
                              color: t.hayCupo
                                  ? ColoresApp.teal
                                  : ColoresApp.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}