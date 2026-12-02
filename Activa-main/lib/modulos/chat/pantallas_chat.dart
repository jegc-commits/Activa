import 'dart:math' as math;

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../datos/estado_app.dart';
import '../../datos/sesion.dart';
import '../../modelos/comunicacion.dart';
import '../../modelos/enums.dart';
import '../../modelos/taller.dart';
import '../../nucleo/componentes/avisos.dart';
import '../../nucleo/componentes/estructura_subpantalla.dart';
import '../../nucleo/componentes/tarjeta_app.dart';
import '../../nucleo/tema/tema_app.dart';
import '../../nucleo/utilidades/formateadores.dart';
import '../../nucleo/utilidades/textos.dart';
import '../../nucleo/utilidades/traducciones.dart';

// ───────── Stickers rápidos (emojis grandes, sin texto) ─────────
const _stickers = <String>[
  '🎉', '👏', '👍', '❤️', '😂', '🔥', '🏆', '⚽',
  '🎨', '📚', '🙌', '✅', '😮', '😢', '🤔', '👀',
];

String _hora(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

// ───────── Fondos disponibles ─────────
class _Fondo {
  const _Fondo(this.nombre, this.colores, {this.puntos = false});
  final String nombre;
  final List<Color> colores;
  final bool puntos;
}

List<_Fondo> get _fondos => <_Fondo>[
  _Fondo('Clásico'.tr, [Color(0xFFF2F7FE), Color(0xFFF2F7FE)]),
  _Fondo('Océano'.tr, [Color(0xFFD9EEFF), Color(0xFFBFE3FF)]),
  _Fondo('Atardecer'.tr, [Color(0xFFFFE6D5), Color(0xFFFFD1E0)]),
  _Fondo('Menta'.tr, [Color(0xFFDDF7EF), Color(0xFFC4EFE0)]),
  _Fondo('Lavanda'.tr, [Color(0xFFE8E2FF), Color(0xFFD3CBFA)]),
  _Fondo('Noche'.tr, [Color(0xFF0A3175), Color(0xFF05245A)]),
  _Fondo('Puntos'.tr, [Color(0xFFF2F7FE), Color(0xFFE6F0FD)], puntos: true),
  _Fondo('Arena'.tr, [Color(0xFFFFF4DC), Color(0xFFFFE9B8)]),
];

class _PuntosPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = const Color(0x1A1B78E2);
    for (double y = 12; y < s.height; y += 28) {
      for (double x = (y ~/ 28).isEven ? 12 : 26; x < s.width; x += 28) {
        c.drawCircle(Offset(x, y), 2.2, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ───────── Fondo animado: burbujas flotando despacito ─────────
class _FondoAnimado extends StatefulWidget {
  const _FondoAnimado({required this.oscuro});
  final bool oscuro;

  @override
  State<_FondoAnimado> createState() => _EstadoFondoAnimado();
}

class _EstadoFondoAnimado extends State<_FondoAnimado>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => CustomPaint(
          painter: _BurbujasPainter(_c.value, claro: !widget.oscuro),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _BurbujasPainter extends CustomPainter {
  _BurbujasPainter(this.t, {required this.claro});
  final double t;
  final bool claro;

  // 10 burbujas con tamaño, posición y velocidad fijas (semilla estable)
  static final _burbujas = List.generate(10, (i) {
    final r = math.Random(i * 97);
    return (
      x: r.nextDouble(),
      y: r.nextDouble(),
      radio: 14.0 + r.nextDouble() * 26,
      vel: 0.4 + r.nextDouble() * 0.6,
      fase: r.nextDouble(),
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    final color = (claro ? ColoresApp.primary : Colors.white)
        .withValues(alpha: claro ? 0.07 : 0.08);
    final pintura = Paint()..color = color;
    for (final b in _burbujas) {
      final y = (1 - ((t * b.vel + b.fase) % 1)) * (size.height + 60) - 30;
      final x = b.x * size.width + math.sin((t + b.fase) * 2 * math.pi) * 14;
      canvas.drawCircle(Offset(x, y), b.radio, pintura);
    }
  }

  @override
  bool shouldRepaint(covariant _BurbujasPainter old) => old.t != t;
}

BoxDecoration _decoFondo(_Fondo f) => BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: f.colores,
  ),
);

// ───────── Lista de chats ─────────
class PantallaListaChats extends StatefulWidget {
  const PantallaListaChats({super.key});
  @override
  State<PantallaListaChats> createState() => _EstadoListaChats();
}

class _EstadoListaChats extends State<PantallaListaChats> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _anclar(EstadoApp s, Taller t) {
    if (!s.toggleAnclarChat(t.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        avisoSnack(
          content: Text('Solo puedes anclar 3 chats'.tr),
          tipo: TipoToast.advertencia,
        ),
      );
    }
  }

  Widget _titulo(String t) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 8, 0, 8),
    child: Text(t,
        style: const TextStyle(
            fontWeight: FontWeight.w800, color: ColoresApp.navy, fontSize: 13)),
  );

  Widget _tarjeta(EstadoApp s, Taller t) {
    final ultimo = s.ultimoMensaje(t.id);
    final fijo = s.chatAnclado(t.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TarjetaApp(
        onTap: () => context.push('/chat/${t.id}'),
        child: Row(children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: t.categoria.color.withValues(alpha: 0.15),
            child: Icon(Icons.groups_rounded, color: t.categoria.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.nombre,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 2),
              Text(
                ultimo == null
                    ? 'Sé el primero en escribir'.tr
                    : '${ultimo.autor.split(' ').first}: ${ultimo.texto}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.black54, fontSize: 12.5),
              ),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            if (ultimo != null)
              Text(_hora(ultimo.fecha),
                  style: const TextStyle(color: Colors.black45, fontSize: 11)),
            const SizedBox(height: 4),
            InkWell(
              onTap: () => _anclar(s, t),
              child: Icon(
                fijo ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                size: 20,
                color: fijo ? ColoresApp.primary : Colors.black38,
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rol = context.read<EstadoSesion>().rol ?? Rol.alumno;
    final s = context.watch<EstadoApp>();
    final q = _q.text.trim().toLowerCase();
    final todos = s
        .chatsOrdenados(rol)
        .where((t) => t.nombre.toLowerCase().contains(q))
        .toList();
    final fijos = todos.where((t) => s.chatAnclado(t.id)).toList();
    final resto = todos.where((t) => !s.chatAnclado(t.id)).toList();

    return EstructuraSubpantalla(
      title: context.tr('perfil.chats'),
      fallback: EstadoSesion.rutaDe(rol),
      child: s.chatsDe(rol).isEmpty
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Aún no tienes chats. Al inscribirte a un club podrás platicar con tu grupo aquí.'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextField(
                  controller: _q,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Buscar chat'.tr,
                  ),
                ),
                const SizedBox(height: 12),
                if (todos.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 30),
                    child: Center(child: Text('Sin resultados'.tr)),
                  ),
                if (fijos.isNotEmpty) ...[
                  _titulo('📌 Anclados'.tr),
                  for (final t in fijos) _tarjeta(s, t),
                ],
                if (resto.isNotEmpty) ...[
                  if (fijos.isNotEmpty) _titulo('Todos los chats'.tr),
                  for (final t in resto) _tarjeta(s, t),
                ],
              ],
            ),
    );
  }
}

// ───────── Conversación ─────────
class PantallaChatGrupal extends StatefulWidget {
  const PantallaChatGrupal({super.key, required this.tallerId});
  final int tallerId;

  @override
  State<PantallaChatGrupal> createState() => _EstadoChatGrupal();
}

class _EstadoChatGrupal extends State<PantallaChatGrupal> {
  final _texto = TextEditingController();
  bool _panelAbierto = false;
  int _pestanaPanel = 0; // 0 = emojis, 1 = stickers

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  void _enviar(Rol rol, {String? texto}) {
    final t = (texto ?? _texto.text).trim();
    if (t.isEmpty) return;
    context.read<EstadoApp>().enviarMensaje(tallerId: widget.tallerId, rol: rol, texto: t);
    if (texto == null) _texto.clear();
  }

  void _alternarPanel() {
    if (_panelAbierto) {
      setState(() => _panelAbierto = false);
    } else {
      FocusScope.of(context).unfocus();
      setState(() => _panelAbierto = true);
    }
  }

  void _verIntegrantes(EstadoApp s, Taller t) {
    final alumnos = s.alumnosDe(t.id);
    final inst = t.instructor;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        expand: false,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: [
            Text(t.nombre,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: ColoresApp.navy)),
            Text('${alumnos.length + 1} integrantes',
                style: const TextStyle(color: ColoresApp.muted, fontSize: 12)),
            const SizedBox(height: 18),
            Text('Instructor del grupo'.tr,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: ColoresApp.teal)),
            const SizedBox(height: 8),
            _tarjetaIntegrante(
              nombre: inst.nombreCompleto,
              correo: inst.correo,
              etiqueta: 'Instructor'.tr,
              color: ColoresApp.teal,
            ),
            const SizedBox(height: 18),
            Text('Alumnos ({0})'.trp([alumnos.length]),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: ColoresApp.navy)),
            const SizedBox(height: 8),
            for (final a in alumnos)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _tarjetaIntegrante(
                  nombre: a.nombreCompleto,
                  correo: a.correo,
                  etiqueta: 'Alumno'.tr,
                  color: ColoresApp.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaIntegrante({
    required String nombre,
    required String correo,
    required String etiqueta,
    required Color color,
  }) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: ColoresApp.background,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: ColoresApp.line),
    ),
    child: Row(children: [
      CircleAvatar(
        radius: 20,
        backgroundColor: color.withValues(alpha: 0.15),
        child: Text(
          nombre.isEmpty ? '?' : nombre[0].toUpperCase(),
          style: TextStyle(color: color, fontWeight: FontWeight.w800),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(nombre.isEmpty ? '(sin nombre)'.tr : nombre,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          Text(correo,
              style: const TextStyle(color: ColoresApp.muted, fontSize: 12)),
        ]),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(etiqueta, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
      ),
    ]),
  );

  void _elegirFondo(EstadoApp s) {
    final actual = s.fondoChat(widget.tallerId);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Fondo del chat'.tr,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: ColoresApp.navy)),
          const SizedBox(height: 16),
          Wrap(spacing: 16, runSpacing: 16, children: [
            for (final (i, f) in _fondos.indexed)
              GestureDetector(
                onTap: () {
                  s.ponerFondoChat(widget.tallerId, i);
                  Navigator.pop(ctx);
                },
                child: Column(children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: f.colores),
                      border: Border.all(
                        color: i == actual ? ColoresApp.primary : ColoresApp.line,
                        width: i == actual ? 3 : 1.5,
                      ),
                    ),
                    child: i == actual
                        ? const Icon(Icons.check_rounded, color: ColoresApp.primary)
                        : null,
                  ),
                  const SizedBox(height: 4),
                  Text(f.nombre, style: const TextStyle(fontSize: 11)),
                ]),
              ),
          ]),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  Widget _separador(DateTime d) {
    final hoy = DateTime.now();
    final txt = mismoDia(d, hoy)
        ? 'Hoy'.tr
        : mismoDia(d, hoy.subtract(const Duration(days: 1)))
        ? 'Ayer'.tr
        : fechaConDia(d);
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(txt, style: const TextStyle(color: ColoresApp.muted, fontSize: 11)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rol = context.read<EstadoSesion>().rol ?? Rol.alumno;
    final s = context.watch<EstadoApp>();
    final t = s.tallerPorId(widget.tallerId);
    final yo = s.nombreChat(rol);
    final fijo = s.chatAnclado(t.id);
    final fondo = _fondos[s.fondoChat(t.id).clamp(0, _fondos.length - 1)];
    final orden = s.mensajesDe(t.id); // del más viejo al más nuevo
    final mensajes = orden.reversed.toList();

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
            onPressed: () => context.canPop() ? context.pop() : context.go('/chats'),
          ),
        ),
        title: GestureDetector(
          onTap: () => _verIntegrantes(s, t),
          behavior: HitTestBehavior.opaque,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.nombre, style: const TextStyle(fontSize: 17)),
            Text('${s.alumnosDe(t.id).length + 1} integrantes',
                style: const TextStyle(fontSize: 11, color: ColoresApp.muted)),
          ]),
        ),
        actions: [
          IconButton(
            tooltip: fijo ? 'Desanclar'.tr : 'Anclar chat'.tr,
            icon: Icon(fijo ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                color: fijo ? ColoresApp.primary : null),
            onPressed: () {
              if (!s.toggleAnclarChat(t.id)) {
                ScaffoldMessenger.of(context).showSnackBar(avisoSnack(
                  content: Text('Solo puedes anclar 3 chats'.tr),
                  tipo: TipoToast.advertencia,
                ));
              }
            },
          ),
          IconButton(
            tooltip: 'Fondo del chat'.tr,
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => _elegirFondo(s),
          ),
        ],
      ),
      body: Container(
        decoration: _decoFondo(fondo),
        child: Stack(
          children: [
            Positioned.fill(child: _FondoAnimado(oscuro: fondo.nombre == 'Noche'.tr)),
            CustomPaint(
              painter: fondo.puntos ? _PuntosPainter() : null,
              child: SafeArea(
                child: Column(children: [
                  Expanded(
                    child: mensajes.isEmpty
                        ? Center(
                            child: Text('Todavía no hay mensajes 👋'.tr,
                                style: TextStyle(color: Colors.black54)))
                        : ListView.builder(
                            reverse: true,
                            padding: const EdgeInsets.all(16),
                            itemCount: mensajes.length,
                            itemBuilder: (_, i) {
                              final m = mensajes[i];
                              final primeroDelDia = i == mensajes.length - 1 ||
                                  !mismoDia(mensajes[i + 1].fecha, m.fecha);
                              return Column(children: [
                                if (primeroDelDia) _separador(m.fecha),
                                _Burbuja(mensaje: m, mio: m.rol == rol && m.autor == yo),
                              ]);
                            },
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 8, 12, 12),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: ColoresApp.line)),
                    ),
                    child: Row(children: [
                      IconButton(
                        tooltip: 'Emojis y stickers'.tr,
                        icon: Icon(
                          _panelAbierto ? Icons.keyboard_rounded : Icons.emoji_emotions_outlined,
                          color: ColoresApp.primary,
                        ),
                        onPressed: _alternarPanel,
                      ),
                      Expanded(
                        child: TextField(
                          controller: _texto,
                          textCapitalization: TextCapitalization.sentences,
                          minLines: 1,
                          maxLines: 4,
                          onTap: () {
                            if (_panelAbierto) setState(() => _panelAbierto = false);
                          },
                          onSubmitted: (_) => _enviar(rol),
                          decoration: InputDecoration(hintText: 'Escribe un mensaje...'.tr),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () => _enviar(rol),
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ]),
                  ),
                  Offstage(
                    offstage: !_panelAbierto,
                    child: SizedBox(
                      height: 280,
                      child: Column(children: [
                        Container(
                          color: Colors.white,
                          child: Row(children: [
                            Expanded(
                              child: TextButton(
                                onPressed: () => setState(() => _pestanaPanel = 0),
                                child: Text('Emojis'.tr,
                                    style: TextStyle(
                                        fontWeight: _pestanaPanel == 0
                                            ? FontWeight.w800
                                            : FontWeight.normal,
                                        color: _pestanaPanel == 0
                                            ? ColoresApp.primary
                                            : ColoresApp.muted)),
                              ),
                            ),
                            Expanded(
                              child: TextButton(
                                onPressed: () => setState(() => _pestanaPanel = 1),
                                child: Text('Stickers'.tr,
                                    style: TextStyle(
                                        fontWeight: _pestanaPanel == 1
                                            ? FontWeight.w800
                                            : FontWeight.normal,
                                        color: _pestanaPanel == 1
                                            ? ColoresApp.primary
                                            : ColoresApp.muted)),
                              ),
                            ),
                          ]),
                        ),
                        Expanded(
                          child: _pestanaPanel == 0
                              ? EmojiPicker(
                                  onEmojiSelected: (_, emoji) =>
                                      _texto.text += emoji.emoji,
                                  config: const Config(
                                    height: 230,
                                    emojiViewConfig: EmojiViewConfig(columns: 8),
                                  ),
                                )
                              : GridView.count(
                                  crossAxisCount: 4,
                                  padding: const EdgeInsets.all(12),
                                  children: [
                                    for (final emo in _stickers)
                                      InkWell(
                                        onTap: () {
                                          _enviar(rol, texto: emo);
                                          setState(() => _panelAbierto = false);
                                        },
                                        child: Center(
                                          child: Text(emo, style: const TextStyle(fontSize: 34)),
                                        ),
                                      ),
                                  ],
                                ),
                        ),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Burbuja extends StatelessWidget {
  const _Burbuja({required this.mensaje, required this.mio});
  final MensajeChat mensaje;
  final bool mio;

  @override
  Widget build(BuildContext context) {
    final esInstructor = mensaje.rol == Rol.instructor;
    final esAdmin = mensaje.rol == Rol.admin;
    return Align(
      alignment: mio ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.76),
        decoration: BoxDecoration(
          color: mio ? ColoresApp.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mio ? 18 : 4),
            bottomRight: Radius.circular(mio ? 4 : 18),
          ),
          border: mio ? null : Border.all(color: ColoresApp.line),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (!mio)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                esInstructor
                    ? '{0} · Instructor'.trp([mensaje.autor])
                    : esAdmin
                    ? '{0} · Admin'.trp([mensaje.autor])
                    : mensaje.autor,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: esInstructor || esAdmin ? ColoresApp.teal : ColoresApp.navy,
                ),
              ),
            ),
          Text(mensaje.texto,
              style: TextStyle(color: mio ? Colors.white : ColoresApp.ink, height: 1.3)),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: Text(_hora(mensaje.fecha),
                style: TextStyle(fontSize: 10, color: mio ? Colors.white70 : Colors.black38)),
          ),
        ]),
      ),
    );
  }
}