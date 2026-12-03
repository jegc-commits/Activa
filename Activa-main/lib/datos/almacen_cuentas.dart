import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../modelos/enums.dart';
import '../modelos/usuario.dart';
import 'bd/fotos_bd.dart';
import 'bd/seguridad.dart';

class CuentaGuardada {
  CuentaGuardada({
    required this.id,
    required this.rol,
    required this.usuario,
    required this.correo,
    required this.nombre,
    required this.apellidoPaterno,
    this.apellidoMaterno = '',
    this.telefono = '',
    this.especialidad = '',
    this.numeroControl = '',
    this.grupo = '',
    this.carrera = '',
    List<int>? tallerIds,
    this.activo = true,
    this.debeCambiarContrasena = false,
    this.sal = '',
    this.hash = '',
  }) : tallerIds = tallerIds ?? [];

  final int id;
  final Rol rol;
  String usuario;
  String correo;
  String nombre;
  String apellidoPaterno;
  String apellidoMaterno;
  String telefono;
  // instructor
  String especialidad;
  List<int> tallerIds;
  // alumno
  String numeroControl;
  String grupo;
  String carrera;
  // acceso
  bool activo;
  bool debeCambiarContrasena;
  String sal;
  String hash;

  String get nombreCompleto =>
      '$nombre $apellidoPaterno $apellidoMaterno'.trim();

  Alumno aAlumno() => Alumno(
    id: id,
    nombre: nombre,
    apellidoPaterno: apellidoPaterno,
    apellidoMaterno: apellidoMaterno,
    correo: correo,
    telefono: telefono.isEmpty ? null : telefono,
    activo: activo,
    numeroControl: numeroControl,
    grupo: grupo,
    carrera: carrera,
  );

  Instructor aInstructor() => Instructor(
    id: id,
    nombre: nombre,
    apellidoPaterno: apellidoPaterno,
    apellidoMaterno: apellidoMaterno,
    correo: correo,
    telefono: telefono.isEmpty ? null : telefono,
    especialidad: especialidad,
    activo: activo,
  );

  static String usuarioDesdeCorreo(String correo) {
    var u = correo
        .split('@')
        .first
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_]'), '_');
    if (!RegExp(r'^[a-z]').hasMatch(u)) u = 'inst_$u';
    if (u.length > 20) u = u.substring(0, 20);
    if (u.length < 4) u = u.padRight(4, '0');
    return u;
  }

  static Rol _rolDesdeTexto(Object? valor) {
    final texto = (valor ?? '').toString().toLowerCase();
    for (final r in Rol.values) {
      if (r.name == texto) return r;
    }
    return Rol.alumno;
  }

  static bool _aBool(Object? valor, {bool porDefecto = false}) {
    if (valor is bool) return valor;
    if (valor is num) return valor != 0;
    if (valor is String) {
      final v = valor.toLowerCase();
      if (v == 'true' || v == '1') return true;
      if (v == 'false' || v == '0') return false;
    }
    return porDefecto;
  }

  factory CuentaGuardada.desdeMapa(Map<String, dynamic> m) {
    return CuentaGuardada(
      id: (m['id'] as num?)?.toInt() ?? 0,
      rol: _rolDesdeTexto(m['rol']),
      usuario: (m['usuario'] ?? '').toString(),
      correo: (m['correo'] ?? '').toString(),
      nombre: (m['nombre'] ?? '').toString(),
      apellidoPaterno: (m['apellido_paterno'] ?? '').toString(),
      apellidoMaterno: (m['apellido_materno'] ?? '').toString(),
      telefono: (m['telefono'] ?? '').toString(),
      especialidad: (m['especialidad'] ?? '').toString(),
      numeroControl: (m['numero_control'] ?? '').toString(),
      grupo: (m['grupo'] ?? '').toString(),
      carrera: (m['carrera'] ?? '').toString(),
      activo: _aBool(m['activo'], porDefecto: true),
      debeCambiarContrasena: _aBool(m['debe_cambiar_contrasena']),
      sal: (m['sal'] ?? '').toString(),
      hash: (m['hash'] ?? '').toString(),
    );
  }

  Map<String, dynamic> aMapaSupabase({bool incluirId = true}) {
    final mapa = <String, dynamic>{
      'rol': rol.name,
      'usuario': usuario.trim().toLowerCase(),
      'correo': correo.trim().toLowerCase(),
      'nombre': nombre.trim(),
      'apellido_paterno': apellidoPaterno.trim(),
      'apellido_materno': apellidoMaterno.trim(),
      'telefono': telefono.trim(),
      'especialidad': especialidad.trim(),
      'numero_control': numeroControl.trim(),
      'grupo': grupo.trim(),
      'carrera': carrera.trim(),
      'activo': activo,
      'debe_cambiar_contrasena': debeCambiarContrasena,
      'sal': sal,
      'hash': hash,
    };
    if (incluirId && id > 0) {
      mapa['id'] = id;
    }
    return mapa;
  }
}

class AlmacenCuentas {
  AlmacenCuentas._(this._cuentas, this._siguienteId, this._db);

  final List<CuentaGuardada> _cuentas;
  final SupabaseClient _db;
  int _siguienteId;
  Future<bool> _cola = Future.value(true);

  /// Columnas de la cuenta sin la foto. La foto se pide aparte solo para la
  /// cuenta que inició sesión, para no descargar las fotos de todo el mundo
  /// cada vez que arranca la app.
  static const _columnasCuenta =
      'id,rol,usuario,correo,nombre,apellido_paterno,apellido_materno,'
      'telefono,especialidad,numero_control,grupo,carrera,activo,'
      'debe_cambiar_contrasena,sal,hash';

  static Future<AlmacenCuentas> cargar() async {
    final db = Supabase.instance.client;
    try {
      final filas = await db
          .from('usuarios')
          .select(_columnasCuenta)
          .order('id', ascending: true)
          .timeout(const Duration(seconds: 8));
      final lista = List<Map<String, dynamic>>.from(filas)
          .map(CuentaGuardada.desdeMapa)
          .toList();
      final maxId = lista.fold<int>(0, (a, c) => c.id > a ? c.id : a);
      return AlmacenCuentas._(lista, maxId + 1, db);
    } catch (e) {
      debugPrint('No se pudieron leer las cuentas desde Supabase: $e');
      return AlmacenCuentas._([], 1, db);
    }
  }

  /// Sincroniza la lista en memoria hacia Supabase.
  /// Se usa `id` como conflicto para que cambiar el nombre de usuario no
  /// duplique la fila (el `usuario` también es único, pero es editable).
  Future<bool> guardar() {
    _cola = _cola.then((_) async {
      try {
        for (final c in _cuentas) {
          await _db
              .from('usuarios')
              .upsert(c.aMapaSupabase(), onConflict: 'id');
        }
        return true;
      } catch (e) {
        debugPrint('No se pudieron guardar las cuentas en Supabase: $e');
        return false;
      }
    });
    return _cola;
  }

  /// Guarda una sola cuenta (edición de datos de perfil o de administración).
  Future<bool> actualizar(CuentaGuardada c) async {
    try {
      await _db
          .from('usuarios')
          .update(c.aMapaSupabase(incluirId: false))
          .eq('id', c.id);
      return true;
    } catch (e) {
      debugPrint('No se pudo actualizar la cuenta en Supabase: $e');
      return false;
    }
  }

  /// Elimina la cuenta de la base y de la lista en memoria.
  Future<bool> eliminar(CuentaGuardada c) async {
    try {
      await _db.from('usuarios').delete().eq('id', c.id);
      _cuentas.remove(c);
      return true;
    } catch (e) {
      debugPrint('No se pudo eliminar la cuenta en Supabase: $e');
      return false;
    }
  }

  /// Vuelve a leer las cuentas desde Supabase (por ejemplo, después de un
  /// borrado masivo) para que la lista en memoria quede sincronizada.
  Future<void> recargar() async {
    try {
      final filas = await _db
          .from('usuarios')
          .select(_columnasCuenta)
          .order('id', ascending: true)
          .timeout(const Duration(seconds: 8));
      final lista = List<Map<String, dynamic>>.from(filas)
          .map(CuentaGuardada.desdeMapa)
          .toList();
      _cuentas
        ..clear()
        ..addAll(lista);
      _siguienteId = lista.fold<int>(0, (a, c) => c.id > a ? c.id : a) + 1;
    } catch (e) {
      debugPrint('No se pudieron recargar las cuentas desde Supabase: $e');
    }
  }

  // ================= FOTO DE PERFIL =================
  // Se guarda en la columna `foto bytea` de la tabla `usuarios`. Se consulta
  // aparte para no bajar todas las fotos al cargar las cuentas.

  /// Foto de perfil guardada de una cuenta (null si no tiene).
  Future<Uint8List?> cargarFotoPerfil(int id) async {
    try {
      final fila = await _db
          .from('usuarios')
          .select('foto')
          .eq('id', id)
          .maybeSingle();
      return fotoDesdeBytea(fila?['foto']);
    } catch (e) {
      debugPrint('No se pudo leer la foto de perfil en Supabase: $e');
      return null;
    }
  }

  /// Guarda (o reemplaza) la foto de perfil de una cuenta.
  Future<bool> guardarFotoPerfil(int id, Uint8List bytes) async {
    try {
      await _db
          .from('usuarios')
          .update({'foto': fotoABytea(bytes)})
          .eq('id', id);
      return true;
    } catch (e) {
      debugPrint('No se pudo guardar la foto de perfil en Supabase: $e');
      return false;
    }
  }

  /// Quita la foto de perfil de una cuenta.
  Future<bool> eliminarFotoPerfil(int id) async {
    try {
      await _db.from('usuarios').update({'foto': null}).eq('id', id);
      return true;
    } catch (e) {
      debugPrint('No se pudo quitar la foto de perfil en Supabase: $e');
      return false;
    }
  }

  List<CuentaGuardada> get cuentas => List.unmodifiable(_cuentas);
  List<CuentaGuardada> get instructores =>
      _cuentas.where((c) => c.rol == Rol.instructor).toList();
  List<CuentaGuardada> get alumnos =>
      _cuentas.where((c) => c.rol == Rol.alumno).toList();
  List<CuentaGuardada> get administradores =>
      _cuentas.where((c) => c.rol == Rol.admin).toList();

  int nuevoId() => _siguienteId++;

  CuentaGuardada? porId(int id) {
    for (final c in _cuentas) {
      if (c.id == id) return c;
    }
    return null;
  }

  CuentaGuardada? porNumeroControl(String control) {
    final c = control.trim();
    if (c.isEmpty) return null;
    for (final u in _cuentas) {
      if (u.rol == Rol.alumno && u.numeroControl == c) return u;
    }
    return null;
  }

  CuentaGuardada? buscarAcceso(String texto) {
    final u = texto.trim().toLowerCase();
    if (u.isEmpty) return null;
    for (final c in _cuentas) {
      if (c.usuario == u ||
          c.correo.toLowerCase() == u ||
          (c.rol == Rol.alumno && c.numeroControl == u)) {
        return c;
      }
    }
    return null;
  }

  bool correoTomado(String correo, {int? excepto}) => _cuentas.any(
    (c) =>
        c.id != excepto &&
        c.correo.toLowerCase() == correo.trim().toLowerCase(),
  );

  bool controlTomado(String control, {int? excepto}) => _cuentas.any(
    (c) =>
        c.id != excepto &&
        c.rol == Rol.alumno &&
        c.numeroControl == control.trim(),
  );

  bool usuarioTomado(String usuario, {int? excepto}) => _cuentas.any(
    (c) => c.id != excepto && c.usuario == usuario.trim().toLowerCase(),
  );

  String usuarioLibre(String base) {
    var u = base;
    var n = 2;
    while (usuarioTomado(u)) {
      final sufijo = '$n';
      final corte = base.length + sufijo.length > 20
          ? 20 - sufijo.length
          : base.length;
      u = '${base.substring(0, corte)}$sufijo';
      n++;
    }
    return u;
  }

  Future<CuentaGuardada?> agregar(CuentaGuardada c) async {
    try {
      final insertada = await _db
          .from('usuarios')
          .insert(c.aMapaSupabase(incluirId: false))
          .select()
          .single();
      final cuentaReal = CuentaGuardada.desdeMapa(insertada);
      _cuentas.add(cuentaReal);
      if (cuentaReal.id >= _siguienteId) {
        _siguienteId = cuentaReal.id + 1;
      }
      return cuentaReal;
    } catch (e) {
      debugPrint('Error al registrar cuenta en Supabase: $e');
      return null;
    }
  }

  void ponerContrasena(
    CuentaGuardada c,
    String contrasena, {
    bool temporal = false,
  }) {
    c.sal = generarSal();
    c.hash = hashContrasena(c.sal, contrasena);
    c.debeCambiarContrasena = temporal;
  }

  bool verificar(CuentaGuardada c, String contrasena) =>
      contrasenaCorrecta(c.sal, c.hash, contrasena);

  static String generarTemporal() {
    const mayus = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const minus = 'abcdefghijkmnpqrstuvwxyz';
    const nums = '23456789';
    const esp = '@#!%*?';
    final r = Random.secure();
    String uno(String s) => s[r.nextInt(s.length)];
    final chars = [
      uno(mayus),
      uno(mayus),
      uno(nums),
      uno(nums),
      uno(esp),
      for (var i = 0; i < 5; i++) uno(minus),
    ]..shuffle(r);
    return chars.join();
  }
}
