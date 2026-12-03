// ===================================================================
// fotos_bd.dart
// Conversión entre los bytes de una imagen (Uint8List) y el formato que
// Supabase/PostgreSQL usa para las columnas `bytea`.
//
// PostgREST entrega una columna `bytea` como texto hexadecimal con el
// prefijo \x (por ejemplo "\x89504e47..."). Al insertar/actualizar se
// manda en ese mismo formato. Estas funciones concentran esa conversión
// para que las fotos de perfil y de los talleres se guarden de verdad.
// ===================================================================

import 'dart:convert';
import 'dart:typed_data';

/// Convierte bytes a texto hexadecimal con prefijo \x (formato `bytea`).
String fotoABytea(Uint8List bytes) {
  final buffer = StringBuffer(r'\x');
  for (final byte in bytes) {
    buffer.write(byte.toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}

/// Convierte lo que devuelve Supabase en una columna `bytea` a bytes.
/// Tolera los formatos que puede entregar PostgREST:
///   - "\x89504e47..." (hexadecimal, el normal)
///   - base64 (por si el proyecto lo devuelve así)
///   - una lista de enteros
///   - null
Uint8List? fotoDesdeBytea(Object? valor) {
  if (valor == null) return null;
  if (valor is Uint8List) return valor;
  if (valor is List<int>) return Uint8List.fromList(valor);
  if (valor is Map && valor['data'] is List) {
    return Uint8List.fromList((valor['data'] as List).cast<int>());
  }
  if (valor is! String) return null;

  final texto = valor.trim();
  if (texto.isEmpty) return null;

  // Formato normal de PostgreSQL: \x + hex
  if (texto.startsWith(r'\x')) {
    return _hexABytes(texto.substring(2));
  }
  if (texto.startsWith('\\x')) {
    return _hexABytes(texto.substring(2));
  }

  // Respaldo: base64 (PostgREST puede usar este formato en algunas
  // configuraciones).
  try {
    return base64Decode(texto);
  } catch (_) {
    // Si no era base64, último intento como hex sin prefijo.
    return _hexABytes(texto);
  }
}

Uint8List? _hexABytes(String hex) {
  if (hex.isEmpty || hex.length.isOdd) return null;
  final bytes = Uint8List(hex.length ~/ 2);
  for (var i = 0; i < bytes.length; i++) {
    final byte = int.tryParse(hex.substring(i * 2, i * 2 + 2), radix: 16);
    if (byte == null) return null;
    bytes[i] = byte;
  }
  return bytes;
}
