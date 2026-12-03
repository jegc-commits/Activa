import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../datos/almacen_cuentas.dart';
import '../../../datos/estado_app.dart';
import '../../../nucleo/componentes/avisos.dart';
import '../../../nucleo/componentes/dialogo_confirmar.dart';
import '../../../nucleo/componentes/estructura_subpantalla.dart';
import '../../../nucleo/componentes/tarjeta_app.dart';
import '../../../nucleo/tema/tema_app.dart';
import '../../../nucleo/utilidades/formateadores.dart';
import '../../../nucleo/utilidades/reglas_contrasena.dart';
import '../../../nucleo/utilidades/validadores.dart';
import '../../../nucleo/utilidades/traducciones.dart';

// ===================================================================
// LISTA DE ADMINISTRADORES
// ===================================================================
class PantallaAdministradores extends StatefulWidget {
  const PantallaAdministradores({super.key});

  @override
  State<PantallaAdministradores> createState() =>
      _EstadoPantallaAdministradores();
}

class _EstadoPantallaAdministradores extends State<PantallaAdministradores> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  // Pide la contraseña del administrador que tiene la sesión abierta.
  // Antes se pedía la contraseña del administrador afectado, pero eso era
  // inseguro: al restablecerle la contraseña, quien la restablece ya la
  // conoce y podía borrar la cuenta. Ahora cada acción sensible se confirma
  // con la contraseña de quien la está haciendo (re-autenticación).
  Future<bool> _pedirMiContrasena({String? accion}) async {
    final s = context.read<EstadoApp>();
    final yo = s.admin;
    if (yo.id == 0) return false;
    final ctrl = TextEditingController();
    String? error;
    bool ver = false;
    bool validando = false;
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          Future<void> validar() async {
            if (validando) return;
            set(() {
              validando = true;
              error = null;
            });
            final valida = await s.verificarContrasenaAdministrador(
              yo.id,
              ctrl.text,
            );
            if (!ctx.mounted) return;
            if (valida) {
              Navigator.of(ctx).pop(true);
            } else {
              set(() {
                validando = false;
                error = 'Contraseña incorrecta'.tr;
              });
            }
          }

          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            title: Text(
              'Confirma tu contraseña'.tr,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: ColoresApp.navy,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  accion == null
                      ? 'Escribe la contraseña de tu cuenta para continuar.'.tr
                      : 'Para {0}, escribe la contraseña de tu cuenta.'.trp([
                          accion,
                        ]),
                ),
                const SizedBox(height: 6),
                Text(
                  yo.nombreCompleto,
                  style: TextStyle(fontSize: 12, color: ColoresApp.muted),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrl,
                  obscureText: !ver,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Contraseña'.tr,
                    errorText: error,
                    suffixIcon: IconButton(
                      icon: Icon(ver ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => set(() => ver = !ver),
                    ),
                  ),
                  onSubmitted: (_) => validar(),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: validando
                    ? null
                    : () => Navigator.of(ctx).pop(false),
                child: Text('Cancelar'.tr),
              ),
              FilledButton(
                onPressed: validando ? null : validar,
                child: Text('Confirmar'.tr),
              ),
            ],
          );
        },
      ),
    );
    // El diálogo todavía se anima al cerrarse; si el controlador se libera
    // de inmediato, el TextField lo vuelve a usar y truena. Se libera un
    // poco después de que termina la animación.
    Future<void>.delayed(const Duration(milliseconds: 500), ctrl.dispose);
    return ok == true;
  }

  Future<void> _editar(CuentaGuardada c) async {
    final ok = await _pedirMiContrasena(
      accion: 'editar a {0}'.trp([c.nombreCompleto]),
    );
    if (!ok || !mounted) return;
    context.push('/admin/administradores/${c.id}/editar');
  }

  Future<void> _cambiarEstado(CuentaGuardada c) async {
    final s = context.read<EstadoApp>();
    final msg = ScaffoldMessenger.of(context);
    final activar = !c.activo;
    final ok = await confirmarAccion(
      context,
      titulo: activar
          ? '¿Activar administrador?'.tr
          : '¿Desactivar administrador?'.tr,
      mensaje: activar
          ? '{0} podrá volver a entrar al panel.'.trp([c.nombreCompleto])
          : '{0} ya no podrá entrar al panel.'.trp([c.nombreCompleto]),
      textoConfirmar: activar ? 'Activar'.tr : 'Desactivar'.tr,
      icono: activar ? Icons.check_circle_outline : Icons.block_rounded,
      peligro: !activar,
    );
    if (!ok || !mounted) return;
    if (!await _pedirMiContrasena(
          accion: activar
              ? 'activar a {0}'.trp([c.nombreCompleto])
              : 'desactivar a {0}'.trp([c.nombreCompleto]),
        ) ||
        !mounted) {
      return;
    }
    final error = await s.cambiarActivoAdministrador(c.id, activar);
    if (!mounted) return;
    msg.showSnackBar(
      avisoSnack(
        content: Text(
          error ??
              (activar
                  ? 'Administrador activado'.tr
                  : 'Administrador desactivado'.tr),
        ),
        tipo: error == null ? TipoToast.exito : TipoToast.error,
      ),
    );
  }

  Future<void> _restablecer(CuentaGuardada c) async {
    final s = context.read<EstadoApp>();
    final ok = await confirmarAccion(
      context,
      titulo: '¿Restablecer contraseña?'.tr,
      mensaje:
          'Se creará una contraseña temporal nueva para {0}.'.trp([c.nombreCompleto]),
      textoConfirmar: 'Restablecer'.tr,
      icono: Icons.lock_reset_rounded,
      peligro: true,
    );
    if (!ok || !mounted) return;
    if (!await _pedirMiContrasena(
          accion: 'restablecer la contraseña de {0}'.trp([c.nombreCompleto]),
        ) ||
        !mounted) {
      return;
    }
    final temporal = AlmacenCuentas.generarTemporal();
    final error = await s.restablecerContrasenaAdministrador(c.id, temporal);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(avisoSnack(content: Text(error), tipo: TipoToast.error));
      return;
    }
    await _mostrarCredenciales(
      context,
      nombre: c.nombreCompleto,
      usuario: c.usuario,
      correo: c.correo,
      contrasena: temporal,
    );
  }

  Future<void> _eliminar(CuentaGuardada c) async {
    final s = context.read<EstadoApp>();
    final msg = ScaffoldMessenger.of(context);
    final ok = await confirmarAccion(
      context,
      titulo: '¿Eliminar administrador?'.tr,
      mensaje:
          'Se borrará la cuenta de {0}. Esta acción no se puede deshacer.'.trp([c.nombreCompleto]),
      textoConfirmar: 'Eliminar'.tr,
      icono: Icons.delete_outline_rounded,
      peligro: true,
    );
    if (!ok || !mounted) return;
    if (!await _confirmarEliminacion(c) || !mounted) return;
    final error = await s.eliminarAdministrador(c.id);
    if (!mounted) return;
    msg.showSnackBar(
      avisoSnack(
        content: Text(error ?? 'Administrador eliminado'.tr),
        tipo: error == null ? TipoToast.exito : TipoToast.error,
      ),
    );
  }

  // Para eliminar se pide escribir el usuario exacto y la contraseña del
  // administrador que está haciendo la acción. Así no basta con conocer o
  // restablecer la contraseña de la cuenta afectada.
  Future<bool> _confirmarEliminacion(CuentaGuardada c) async {
    final s = context.read<EstadoApp>();
    final yo = s.admin;
    if (yo.id == 0) return false;
    final usuarioCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String? errorUsuario;
    String? errorPass;
    bool ver = false;
    bool validando = false;
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          Future<void> validar() async {
            if (validando) return;
            final escrito = usuarioCtrl.text
                .trim()
                .replaceFirst('@', '')
                .toLowerCase();
            if (escrito != c.usuario.toLowerCase()) {
              set(
                () => errorUsuario =
                    'Escribe el usuario exacto: @${c.usuario}'.tr,
              );
              return;
            }
            set(() {
              validando = true;
              errorUsuario = null;
              errorPass = null;
            });
            final valida = await s.verificarContrasenaAdministrador(
              yo.id,
              passCtrl.text,
            );
            if (!ctx.mounted) return;
            if (valida) {
              Navigator.of(ctx).pop(true);
            } else {
              set(() {
                validando = false;
                errorPass = 'Contraseña incorrecta'.tr;
              });
            }
          }

          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            title: Text(
              'Eliminar administrador'.tr,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: ColoresApp.navy,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Para eliminar a {0}, escribe su usuario y la contraseña de tu cuenta.'.trp([
                      c.nombreCompleto,
                    ]),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: usuarioCtrl,
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: 'Usuario a eliminar'.tr,
                      hintText: '@${c.usuario}',
                      errorText: errorUsuario,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passCtrl,
                    obscureText: !ver,
                    decoration: InputDecoration(
                      labelText: 'Tu contraseña'.tr,
                      hintText: yo.nombreCompleto,
                      errorText: errorPass,
                      suffixIcon: IconButton(
                        icon: Icon(
                          ver ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () => set(() => ver = !ver),
                      ),
                    ),
                    onSubmitted: (_) => validar(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: validando
                    ? null
                    : () => Navigator.of(ctx).pop(false),
                child: Text('Cancelar'.tr),
              ),
              FilledButton(
                onPressed: validando ? null : validar,
                style: FilledButton.styleFrom(
                  backgroundColor: ColoresApp.danger,
                ),
                child: Text('Eliminar'.tr),
              ),
            ],
          );
        },
      ),
    );
    // Igual que arriba: esperar a que termine la animación antes de liberar
    // los controladores que usan los TextField del diálogo.
    Future<void>.delayed(const Duration(milliseconds: 500), () {
      usuarioCtrl.dispose();
      passCtrl.dispose();
    });
    return ok == true;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<EstadoApp>();
    final yo = s.admin.id;
    final q = _search.text.trim().toLowerCase();
    final lista = s.administradores.where((c) {
      return q.isEmpty ||
          c.nombreCompleto.toLowerCase().contains(q) ||
          c.correo.toLowerCase().contains(q) ||
          c.usuario.toLowerCase().contains(q);
    }).toList();

    // FIX: Material como ancestro para TextField / ListTile / InkWell.
    return EstructuraSubpantalla(
      title: 'Administradores'.tr,
      fallback: '/admin',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Administradores'.tr,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: ColoresApp.navy,
            ),
          ),
          Text(
            s.administradores.length == 1
                ? '1 administrador con acceso al panel'.tr
                : '{0} administradores con acceso al panel'.trp([s.administradores.length]),
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Buscar por nombre, correo o usuario'.tr,
            ),
          ),
          const SizedBox(height: 12),
          if (lista.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: 30),
              child: Center(
                child: Text('No hay administradores con ese filtro'.tr),
              ),
            ),
          for (final c in lista)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TarjetaApp(
                onTap: () => _editar(c),
                child: Row(
                  children: [
                    Opacity(
                      opacity: c.activo ? 1 : 0.45,
                      child: CircleAvatar(
                        backgroundColor: ColoresApp.background,
                        child: Text(
                          iniciales(c.nombre, c.apellidoPaterno),
                          style: const TextStyle(
                            color: ColoresApp.navy,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  c.nombreCompleto,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: c.activo ? null : Colors.black45,
                                  ),
                                ),
                              ),
                              if (c.id == yo) ...[
                                const SizedBox(width: 6),
                                _chip('Tú'.tr, ColoresApp.primary),
                              ],
                            ],
                          ),
                          Text(
                            '@${c.usuario} · ${c.correo}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black45,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              _chip(
                                c.activo ? 'Activo'.tr : 'Desactivado'.tr,
                                c.activo ? ColoresApp.teal : ColoresApp.danger,
                              ),
                              if (c.debeCambiarContrasena)
                                _chip(
                                  'Contraseña temporal'.tr,
                                  ColoresApp.warning,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (v) {
                        switch (v) {
                          case 'editar':
                            _editar(c);
                            break;
                          case 'estado':
                            _cambiarEstado(c);
                            break;
                          case 'contrasena':
                            _restablecer(c);
                            break;
                          case 'eliminar':
                            _eliminar(c);
                            break;
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'editar',
                          child: Text('Editar'.tr),
                        ),
                        PopupMenuItem(
                          value: 'estado',
                          child: Text(c.activo ? 'Desactivar'.tr : 'Activar'.tr),
                        ),
                        PopupMenuItem(
                          value: 'contrasena',
                          child: Text('Restablecer contraseña'.tr),
                        ),
                        PopupMenuItem(
                          value: 'eliminar',
                          child: Text('Eliminar'.tr),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => context.push('/admin/administradores/nuevo'),
            icon: const Icon(Icons.admin_panel_settings_rounded),
            label: Text('Agregar administrador'.tr),
          ),
        ],
      ),
    );
  }

  Widget _chip(String texto, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      texto,
      style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700),
    ),
  );
}

// ===================================================================
// FORMULARIO DE ADMINISTRADOR (crear / editar)
// ===================================================================
class PantallaFormularioAdministrador extends StatefulWidget {
  const PantallaFormularioAdministrador({super.key, this.administradorId});

  /// null = crear; con id = editar
  final int? administradorId;

  @override
  State<PantallaFormularioAdministrador> createState() =>
      _EstadoPantallaFormularioAdministrador();
}

class _EstadoPantallaFormularioAdministrador
    extends State<PantallaFormularioAdministrador> {
  final _form = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _pat = TextEditingController();
  final _mat = TextEditingController();
  final _correo = TextEditingController();
  final _telefono = TextEditingController();
  final _pass = TextEditingController(text: AlmacenCuentas.generarTemporal());

  CuentaGuardada? _edit;
  bool _verPass = false;
  bool _guardando = false;

  bool get _editando => widget.administradorId != null;

  @override
  void initState() {
    super.initState();
    final id = widget.administradorId;
    if (id == null) return;
    for (final c in context.read<EstadoApp>().administradores) {
      if (c.id == id) {
        _edit = c;
        _nombre.text = c.nombre;
        _pat.text = c.apellidoPaterno;
        _mat.text = c.apellidoMaterno;
        _correo.text = c.correo;
        _telefono.text = c.telefono;
        break;
      }
    }
  }

  @override
  void dispose() {
    for (final c in [_nombre, _pat, _mat, _correo, _telefono, _pass]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(t, style: const TextStyle(fontWeight: FontWeight.bold)),
  );

  void _snack(String t, {TipoToast? tipo}) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(avisoSnack(content: Text(t), tipo: tipo));

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    final s = context.read<EstadoApp>();
    final msg = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final n = capitalizar(_nombre.text);
    final p = capitalizar(_pat.text);
    final m = capitalizar(_mat.text);
    final correo = _correo.text.trim().toLowerCase();
    final telefono = _telefono.text.trim();

    final ok = await confirmarAccion(
      context,
      titulo: _editando ? '¿Guardar cambios?'.tr : '¿Agregar administrador?'.tr,
      mensaje: _editando
          ? 'Se actualizarán los datos de {0} {1}.'.trp([n, p])
          : 'Se dará acceso al panel a {0} {1} con una contraseña temporal.'.trp([n, p]),
      textoConfirmar: _editando ? 'Guardar'.tr : 'Agregar'.tr,
      icono: _editando
          ? Icons.save_rounded
          : Icons.admin_panel_settings_rounded,
    );
    if (!ok || !mounted) return;
    setState(() => _guardando = true);

    if (!_editando) {
      final r = await s.crearAdministrador(
        nombre: n,
        paterno: p,
        materno: m,
        correo: correo,
        telefono: telefono,
        contrasena: _pass.text,
      );
      if (!mounted) return;
      setState(() => _guardando = false);
      if (r.error != null || r.cuenta == null) {
        _snack(r.error ?? 'Error: no se pudo crear el administrador'.tr);
        return;
      }
      await _mostrarCredenciales(
        context,
        nombre: '$n $p',
        usuario: r.cuenta!.usuario,
        correo: r.cuenta!.correo,
        contrasena: _pass.text,
      );
      if (!mounted) return;
      router.pop();
      msg.showSnackBar(
        avisoSnack(
          content: Text('Administrador agregado'.tr),
          tipo: TipoToast.exito,
        ),
      );
      return;
    }

    final error = await s.editarAdministrador(
      widget.administradorId!,
      nombre: n,
      paterno: p,
      materno: m,
      correo: correo,
      telefono: telefono,
    );
    if (!mounted) return;
    setState(() => _guardando = false);
    if (error != null) {
      _snack(error, tipo: TipoToast.error);
      return;
    }
    router.pop();
    msg.showSnackBar(
      avisoSnack(
        content: Text('Cambios guardados'.tr),
        tipo: TipoToast.exito,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_editando && _edit == null) {
      return EstructuraSubpantalla(
        title: 'Editar administrador'.tr,
        fallback: '/admin/administradores',
        child: Center(child: Text('No se encontró al administrador'.tr)),
      );
    }

    final reglas = ReglasContrasena(_pass.text);

    return EstructuraSubpantalla(
      title: _editando ? 'Editar administrador'.tr : 'Agregar administrador'.tr,
      fallback: '/admin/administradores',
      child: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ColoresApp.mist,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(Icons.shield_outlined, color: ColoresApp.primary),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Los administradores pueden crear, editar y eliminar talleres, alumnos, instructores y catálogos.'.tr,
                      style: TextStyle(fontSize: 12, color: ColoresApp.muted),
                    ),
                  ),
                ],
              ),
            ),
            _label('Nombre(s)'),
            TextFormField(
              controller: _nombre,
              textCapitalization: TextCapitalization.words,
              inputFormatters: formatoNombre(),
              decoration: InputDecoration(hintText: 'Ej. María Fernanda'.tr),
              validator: (v) => validarNombre(v, campo: 'El nombre'.tr),
            ),
            _label('Apellido paterno'.tr),
            TextFormField(
              controller: _pat,
              textCapitalization: TextCapitalization.words,
              inputFormatters: formatoNombre(),
              decoration: InputDecoration(hintText: 'Ej. García'.tr),
              validator: (v) => validarNombre(v, campo: 'El apellido'.tr),
            ),
            _label('Apellido materno (opcional)'.tr),
            TextFormField(
              controller: _mat,
              textCapitalization: TextCapitalization.words,
              inputFormatters: formatoNombre(),
              decoration: InputDecoration(hintText: 'Ej. López'.tr),
              validator: (v) =>
                  validarNombre(v, campo: 'El apellido'.tr, obligatorio: false),
            ),
            _label('Correo electrónico'.tr),
            TextFormField(
              controller: _correo,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(hintText: 'nombre@correo.com'),
              validator: validarCorreoInstitucional,
            ),
            _label('Teléfono (opcional)'.tr),
            TextFormField(
              controller: _telefono,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(hintText: '10 dígitos'.tr),
            ),
            if (!_editando) ...[
              _label('Contraseña inicial'.tr),
              TextFormField(
                controller: _pass,
                obscureText: !_verPass,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Mínimo 8 caracteres'.tr,
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: _verPass ? 'Ocultar'.tr : 'Mostrar'.tr,
                        icon: Icon(
                          _verPass ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () => setState(() => _verPass = !_verPass),
                      ),
                      IconButton(
                        tooltip: 'Generar otra'.tr,
                        icon: const Icon(Icons.autorenew_rounded),
                        onPressed: () => setState(() {
                          _pass.text = AlmacenCuentas.generarTemporal();
                          _verPass = true;
                        }),
                      ),
                    ],
                  ),
                ),
                validator: (v) => ReglasContrasena(v ?? '').valid
                    ? null
                    : 'Usa 8+ caracteres, una mayúscula y un número'.tr,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var i = 0; i < 4; i++)
                    Expanded(
                      child: Container(
                        height: 5,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(
                          color: i < reglas.score
                              ? (reglas.score >= 3
                                    ? ColoresApp.teal
                                    : ColoresApp.warning)
                              : ColoresApp.line,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  Text(
                    reglas.label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: ColoresApp.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Al entrar por primera vez se le pedirá cambiarla.'.tr,
                style: TextStyle(fontSize: 11, color: ColoresApp.muted),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              icon: _guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(_editando ? Icons.save_rounded : Icons.check_rounded),
              label: Text(
                _guardando
                    ? 'Guardando...'
                    : (_editando ? 'Guardar cambios'.tr : 'Agregar administrador'.tr),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: _guardando ? null : () => context.pop(),
              child: Text('Cancelar'.tr),
            ),
          ],
        ),
      ),
    );
  }
}

// Ventanita con los datos de acceso del nuevo administrador.
Future<void> _mostrarCredenciales(
  BuildContext context, {
  required String nombre,
  required String usuario,
  required String correo,
  required String contrasena,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      title: Text(
        'Datos de acceso'.tr,
        style: TextStyle(fontWeight: FontWeight.w800, color: ColoresApp.navy),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Entrégaselos a {0}. Puede entrar con el usuario o el correo:'.trp([nombre]),
          ),
          const SizedBox(height: 12),
          _dato('Usuario'.tr, usuario),
          const SizedBox(height: 8),
          _dato('Correo'.tr, correo),
          const SizedBox(height: 8),
          _dato('Contraseña temporal'.tr, contrasena, destacado: true),
          const SizedBox(height: 12),
          Text(
            'Al iniciar sesión por primera vez se le pedirá crear una contraseña nueva.'.tr,
            style: TextStyle(fontSize: 11, color: ColoresApp.muted),
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text('Entendido'.tr),
        ),
      ],
    ),
  );
}

Widget _dato(String etiqueta, String valor, {bool destacado = false}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      etiqueta,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: ColoresApp.muted,
      ),
    ),
    const SizedBox(height: 3),
    Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ColoresApp.mist,
        borderRadius: BorderRadius.circular(12),
      ),
      child: SelectableText(
        valor,
        style: TextStyle(
          fontSize: destacado ? 18 : 14,
          fontWeight: destacado ? FontWeight.w800 : FontWeight.w600,
          letterSpacing: destacado ? 1.2 : 0,
        ),
      ),
    ),
  ],
);
