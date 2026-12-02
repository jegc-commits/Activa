import '../../../nucleo/componentes/avatar_activa.dart';
import '../../../modelos/enums.dart';
import '../../../datos/sesion.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../nucleo/tema/tema_app.dart';
import '../../../nucleo/utilidades/formateadores.dart';
import '../../../nucleo/componentes/tarjeta_app.dart';
import '../../../datos/estado_app.dart';
import '../../../datos/constantes_app.dart';
import '../componentes/miniatura_taller.dart';
import '../../../nucleo/servicios/sonidos.dart';

import '../../../nucleo/componentes/dialogo_confirmar.dart';

import '../../../modelos/inscripcion.dart';
import '../../../nucleo/servicios/documentos.dart';
import '../../../nucleo/utilidades/textos.dart';
import '../../../nucleo/utilidades/traducciones.dart';

// Estructura común de las sub-pantallas (flecha atrás + título)
class _Sub extends StatelessWidget {
  const _Sub(this.title, this.child);
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: ColoresApp.background,
      scrolledUnderElevation: 0,
      leading: BackButton(
        onPressed: () =>
            context.canPop() ? context.pop() : context.go('/alumno/perfil'),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          color: ColoresApp.navy,
        ),
      ),
    ),
    body: SafeArea(child: child),
  );
}

class _Linea extends StatelessWidget {
  const _Linea(this.label, this.value, {this.chip = false});
  final String label;
  final String value;
  final bool chip;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(color: Colors.black45, fontSize: 12),
          ),
        ),
        Expanded(
          child: chip
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: ColoresApp.teal.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      value,
                      style: const TextStyle(
                        color: ColoresApp.teal,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                )
              : Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
      ],
    ),
  );
}

// ───────────────────────── Perfil ─────────────────────────
class PantallaPerfil extends StatelessWidget {
  const PantallaPerfil({super.key});

  Widget _atajo(IconData i, String t, String sub, Color col, VoidCallback f) =>
      Expanded(
        child: TarjetaApp(
          onTap: f,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: col.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(i, color: col),
              ),
              const SizedBox(height: 12),
              Text(
                t,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: ColoresApp.navy,
                  fontSize: 14,
                ),
              ),
              Text(
                sub,
                style: const TextStyle(color: ColoresApp.muted, fontSize: 11),
              ),
            ],
          ),
        ),
      );

  Widget _fila(IconData i, String t, VoidCallback f) => ListTile(
    leading: Icon(i, color: ColoresApp.primary),
    title: Text(t, style: const TextStyle(fontWeight: FontWeight.bold)),
    trailing: const Icon(Icons.chevron_right, color: Colors.black38),
    onTap: f,
  );

  Widget _seccion(String t) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 22, 0, 8),
    child: Text(
      t,
      style: const TextStyle(
        fontWeight: FontWeight.w800,
        color: ColoresApp.navy,
        fontSize: 15,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = context.watch<EstadoApp>();
    final a = s.alumno;
    final usuario = context.watch<EstadoSesion>().usuarioDe(Rol.alumno);
    final h = s.sesionesRealizadas;
    final favs = s.talleres.where((t) => s.esFavorito(t.id)).length;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: ColoresApp.heroGradient,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () => context.push('/perfil/editar'),
                    child: Stack(
                      children: [
                        AvatarActiva(
                          rol: Rol.alumno,
                          iniciales: inicialesDe(a.nombre),
                          radio: 48,
                          borde: true,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit_rounded,
                              size: 14,
                              color: ColoresApp.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    a.nombreCompleto,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: FuentesApp.century,
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '@$usuario · ${a.numeroControl}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.20),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _DatoPerfil('$h', context.tr('perfil.horas')),
                        _DatoPerfil(
                          '${s.misInscripciones.length}',
                          context.tr('perfil.talleres'),
                        ),
                        _DatoPerfil('$favs', context.tr('perfil.favoritos')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _atajo(
                    Icons.calendar_today,
                    context.tr('nav.actividades'),
                    '${s.misInscripciones.length} activas',
                    ColoresApp.primary,
                    () => context.go('/alumno/talleres'),
                  ),
                  const SizedBox(width: 12),
                  _atajo(
                    Icons.description,
                    context.tr('perfil.comprobantes'),
                    'Descarga en PDF'.tr,
                    ColoresApp.teal,
                    () => context.push('/perfil/comprobantes'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _atajo(
                    Icons.bar_chart,
                    context.tr('perfil.progreso'),
                    textoSesiones(h),
                    ColoresApp.warning,
                    () => context.push('/perfil/progreso'),
                  ),
                  const SizedBox(width: 12),
                  _atajo(
                    Icons.favorite,
                    context.tr('perfil.misFavoritos'),
                    '$favs guardadas',
                    ColoresApp.danger,
                    () => context.push('/perfil/favoritos'),
                  ),
                ],
              ),
              _seccion(context.tr('perfil.comunidad')),
              TarjetaApp(
                padding: EdgeInsets.zero,
                child: Column(
                  children: ListTile.divideTiles(
                    context: context,
                    tiles: [
                      _fila(
                        Icons.forum_rounded,
                        context.tr('perfil.chats'),
                        () => context.push('/chats'),
                      ),
                      _fila(
                        Icons.rate_review_rounded,
                        context.tr('perfil.encuestas'),
                        () => context.push('/encuestas'),
                      ),
                    ],
                  ).toList(),
                ),
              ),
              _seccion(context.tr('perfil.cuenta')),
              TarjetaApp(
                padding: EdgeInsets.zero,
                child: Column(
                  children: ListTile.divideTiles(
                    context: context,
                    tiles: [
                      _fila(
                        Icons.school,
                        context.tr('perfil.academicos'),
                        () => context.push('/perfil/academico'),
                      ),
                      _fila(
                        Icons.edit,
                        context.tr('perfil.editar'),
                        () => context.push('/perfil/editar'),
                      ),
                      _fila(
                        Icons.settings,
                        context.tr('perfil.config'),
                        () => context.push('/perfil/configuracion'),
                      ),
                    ],
                  ).toList(),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => cerrarSesionConfirmando(context),
                  child: Text(
                    context.tr('perfil.cerrar'),
                    style: const TextStyle(color: ColoresApp.danger),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DatoPerfil extends StatelessWidget {
  const _DatoPerfil(this.valor, this.etiqueta);
  final String valor, etiqueta;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        valor,
        style: TextStyle(
          fontFamily: FuentesApp.century,
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      Text(
        etiqueta,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.75),
          fontSize: 11,
        ),
      ),
    ],
  );
}

// ───────────────────── Datos académicos ─────────────────────
class PantallaDatosAcademicos extends StatelessWidget {
  const PantallaDatosAcademicos({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<EstadoApp>();
    final a = s.alumno;
    final h = s.sesionesRealizadas;
    return _Sub(
      'Mis datos académicos'.tr,
      ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TarjetaApp(
            child: Row(
              children: [
                AvatarActiva(
                  rol: Rol.alumno,
                  iniciales: inicialesDe(a.nombre),
                  radio: 26,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.nombreCompleto,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Número de Control: {0}'.trp([a.numeroControl]),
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
          TarjetaApp(
            child: Column(
              children: [
                _Linea(
                  'Universidad'.tr,
                  'Universidad Tecnológica del Norte de Guanajuato'.tr,
                ),
                _Linea('Especialidad'.tr, a.carrera),
                _Linea('Grupo'.tr, a.grupo),
                _Linea('Periodo'.tr, periodoActual),
                _Linea('Estatus'.tr, 'Activo'.tr, chip: true),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TarjetaApp(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Taller paraescolar'.tr,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      textoSesiones(h),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  h == 0
                      ? 'Aún no tienes sesiones registradas.'.tr
                      : 'Vas sumando sesiones en tu taller paraescolar.'.tr,
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────── Comprobantes ─────────────────────
class _Doc {
  const _Doc(
    this.esSesiones,
    this.titulo,
    this.detalle, {
    this.locked = false,
    this.ins,
  });
  final bool esSesiones;
  final String titulo;
  final String detalle;
  final bool locked;
  final Inscripcion? ins;
}

class PantallaComprobantes extends StatefulWidget {
  const PantallaComprobantes({super.key});
  @override
  State<PantallaComprobantes> createState() => _EstadoPantallaComprobantes();
}

class _EstadoPantallaComprobantes extends State<PantallaComprobantes> {
  int _tab = 0; // 0 inscripciones, 1 horas, 2 todos

  Future<void> _descargar(BuildContext context, _Doc d, EstadoApp s) =>
      descargarPdfConfirmando(
        context,
        nombreDoc: d.titulo,
        generar: () => d.ins != null
            ? Documentos.comprobanteInscripcion(d.ins!)
            : Documentos.constanciaSesiones(s.alumno, s.sesionesRealizadas),
      );

  @override
  Widget build(BuildContext context) {
    final s = context.watch<EstadoApp>();
    final h = s.sesionesRealizadas;
    final docs = <_Doc>[
      for (final i in s.misInscripciones)
        _Doc(
          false,
          'Comprobante de inscripción'.tr,
          '{0} · Folio {1}\nEmitido el {2}'.trp([i.taller.nombre, i.folio, fechaLarga(i.fechaInscripcion)]),
          ins: i,
        ),
      _Doc(
        true,
        'Constancia de sesiones'.tr,
        '{0} acumuladas\nActualizada hoy'.trp([textoSesiones(h)]),
      ),
    ];
    final visibles = docs
        .where((d) => _tab == 2 || (_tab == 1) == d.esSesiones)
        .toList();

    return _Sub(
      'Mis comprobantes'.tr,
      ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              for (final (i, t) in [
                'Inscripciones'.tr,
                'Sesiones'.tr,
                'Todos'.tr,
              ].indexed) ...[
                ChoiceChip(
                  label: Text(t),
                  selected: _tab == i,
                  onSelected: (_) => setState(() => _tab = i),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 12),
          for (final d in visibles)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TarjetaApp(
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: ColoresApp.background,
                      child: Icon(
                        Icons.description,
                        color: d.locked ? Colors.black26 : ColoresApp.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.titulo,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            d.detalle,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        d.locked ? Icons.lock : Icons.download,
                        color: d.locked ? Colors.black26 : ColoresApp.primary,
                      ),
                      onPressed: d.locked
                          ? null
                          : () => _descargar(context, d, s),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ColoresApp.teal.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Presenta tus comprobantes con tu instructor o en la coordinación cuando te los pidan.'.tr,
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────── Progreso ─────────────────────
class _Estadistica extends StatelessWidget {
  const _Estadistica(this.icon, this.value, this.label);
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: TarjetaApp(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: ColoresApp.primary),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: ColoresApp.navy,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.black54, fontSize: 11),
          ),
        ],
      ),
    ),
  );
}

class PantallaProgreso extends StatelessWidget {
  const PantallaProgreso({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<EstadoApp>();
    final h = s.sesionesRealizadas;
    return _Sub(
      'Mi progreso'.tr,
      ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TarjetaApp(
            child: Column(
              children: [
                SizedBox(
                  width: 170,
                  height: 170,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: 1,
                          strokeWidth: 14,
                          backgroundColor: ColoresApp.background,
                          color: ColoresApp.primary,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$h',
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                              color: ColoresApp.navy,
                            ),
                          ),
                          Text(
                            nombreSesiones(h),
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  h == 0
                      ? 'Aún no tienes sesiones registradas'.tr
                      : '¡Sigue sumando sesiones!'.tr,
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _Estadistica(
                Icons.star,
                '${s.misInscripciones.length}',
                'Talleres'.tr,
              ),
              const SizedBox(width: 10),
              _Estadistica(
                Icons.access_time,
                '${s.sesionesDelMes}',
                'Este mes'.tr,
              ),
              const SizedBox(width: 10),
              _Estadistica(
                Icons.check_circle,
                '${s.porcentajeAsistencia} %',
                'Asistencia'.tr,
              ),
            ],
          ),
          const SizedBox(height: 12),
          TarjetaApp(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sesiones por taller'.tr,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),
                for (final i in s.misInscripciones)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        MiniaturaTaller(i.taller, size: 38),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            i.taller.nombre,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          textoSesiones(s.sesionesDe(i.folio)),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Recomendaciones(s),
        ],
      ),
    );
  }
}

// ───────────────────── Configuración ─────────────────────
class PantallaConfiguracion extends StatefulWidget {
  const PantallaConfiguracion({super.key});
  @override
  State<PantallaConfiguracion> createState() => _EstadoPantallaConfiguracion();
}

class _EstadoPantallaConfiguracion extends State<PantallaConfiguracion> {
  // TODO: persistir en backend (hoy no hay tabla de preferencias)
  bool _avisos = true, _horario = true, _recordatorios = true, _cupos = false;

  Widget _sw(String t, IconData i, bool v, ValueChanged<bool> f) =>
      SwitchListTile(
        secondary: Icon(i, color: ColoresApp.primary),
        title: Text(t, style: const TextStyle(fontWeight: FontWeight.bold)),
        value: v,
        onChanged: (x) => setState(() => f(x)),
      );

  Widget _nav(String t, IconData i, VoidCallback f, {String? trailing}) =>
      ListTile(
        leading: Icon(i, color: ColoresApp.primary),
        title: Text(t, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailing != null)
              Text(trailing, style: const TextStyle(color: Colors.black45)),
            const Icon(Icons.chevron_right, color: Colors.black38),
          ],
        ),
        onTap: f,
      );

  Widget _title(String t) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 0, 8),
    child: Text(
      t,
      style: const TextStyle(
        fontWeight: FontWeight.w800,
        color: ColoresApp.navy,
        fontSize: 16,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return _Sub(
      'Configuración'.tr,
      ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _title('Notificaciones'.tr),
          TarjetaApp(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _sw(
                  'Avisos de talleres'.tr,
                  Icons.notifications,
                  _avisos,
                  (v) => _avisos = v,
                ),
                _sw(
                  'Cambios de horario'.tr,
                  Icons.access_time,
                  _horario,
                  (v) => _horario = v,
                ),
                _sw(
                  'Recordatorios de clase'.tr,
                  Icons.calendar_today,
                  _recordatorios,
                  (v) => _recordatorios = v,
                ),
                _sw('Cupos disponibles'.tr, Icons.star, _cupos, (v) => _cupos = v),
                _sw(
                  'Sonidos de la app'.tr,
                  Icons.volume_up_rounded,
                  Sonidos.activados,
                  (v) => Sonidos.activados = v,
                ),
              ],
            ),
          ),
          _title('Cuenta'.tr),
          TarjetaApp(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _nav(
                  'Cambiar contraseña'.tr,
                  Icons.lock,
                  () => context.push('/olvide-contrasena'),
                ),
                _nav(
                  'Idioma'.tr,
                  Icons.language,
                  () => context.push('/perfil/idioma'),
                  trailing: idiomas[context.watch<EstadoSesion>().idioma],
                ),
              ],
            ),
          ),
          _title('Privacidad y ayuda'.tr),
          TarjetaApp(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _nav(
                  'Acerca de la aplicación'.tr,
                  Icons.info_outline_rounded,
                  () => context.push('/perfil/acerca'),
                ),
                _nav(
                  'Aviso de privacidad'.tr,
                  Icons.shield,
                  () => context.push('/perfil/privacidad'),
                ),
                _nav(
                  'Ayuda y soporte'.tr,
                  Icons.help_outline,
                  () => context.push('/perfil/ayuda'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => cerrarSesionConfirmando(context),
            child: Text(
              'Cerrar sesión'.tr,
              style: TextStyle(color: ColoresApp.danger),
            ),
          ),
          Center(
            child: Text(
              'ACTIVA · Versión 1.0'.tr,
              style: TextStyle(color: Colors.black38, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _Recomendaciones extends StatelessWidget {
  const _Recomendaciones(this.s);
  final EstadoApp s;

  @override
  Widget build(BuildContext context) {
    final h = s.sesionesRealizadas;
    final mias = s.misInscripciones;

    final consejos = <(IconData, String)>[];
    if (mias.isEmpty) {
      consejos.add((
        Icons.add_circle_outline,
        'Aún no tienes talleres. Inscríbete a uno para empezar a sumar sesiones.'.tr,
      ));
    } else {
      consejos.add((
        Icons.emoji_events_rounded,
        h == 0
            ? 'Todavía no tienes sesiones registradas en tus talleres.'.tr
            : 'Llevas {0} acumuladas. ¡Descarga tu constancia en Mis comprobantes!'.trp([textoSesiones(h)]),
      ));
      if (s.porcentajeAsistencia < 85) {
        consejos.add((
          Icons.event_available_rounded,
          'Tu asistencia es de {0} %. Procura no faltar para que cada sesión sume.'.trp([s.porcentajeAsistencia]),
        ));
      }
    }

    final sugeridas =
        s.talleres
            .where((t) => t.activo && t.hayCupo && !s.estaInscrito(t.id))
            .toList()
          ..sort(
            (a, b) => (s.esFavorito(b.id) ? 1 : 0).compareTo(
              s.esFavorito(a.id) ? 1 : 0,
            ),
          );

    return TarjetaApp(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_rounded, color: ColoresApp.warning),
              SizedBox(width: 8),
              Text(
                'Recomendaciones'.tr,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final (i, t) in consejos)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(i, size: 20, color: ColoresApp.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      t,
                      style: const TextStyle(fontSize: 13, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          if (sugeridas.isNotEmpty) ...[
            const Divider(height: 24),
            Text(
              'Talleres para ti'.tr,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            for (final t in sugeridas.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    MiniaturaTaller(t, size: 42),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.nombre,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            t.horarioTexto.replaceAll(' | ', ' · '),
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.push('/taller/${t.id}'),
                      child: Text('Ver'.tr),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}