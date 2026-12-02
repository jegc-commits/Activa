import 'package:flutter/services.dart';
import 'traducciones.dart';

final _letras = RegExp(r"^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]+(?:[ '\-][A-Za-zÁÉÍÓÚÜÑáéíóúüñ]+)*$");

/// Solo deja escribir letras, espacios, ' y -
List<TextInputFormatter> formatoNombre({int max = 40}) => [
  FilteringTextInputFormatter.allow(RegExp(r"[A-Za-zÁÉÍÓÚÜÑáéíóúüñ '\-]")),
  LengthLimitingTextInputFormatter(max),
];

String? validarNombre(
  String? v, {
  String? campo,
  bool obligatorio = true,
  int min = 2,
  int max = 40,
}) {
  final c = campo ?? 'El nombre'.tr;
  final t = (v ?? '').trim();
  if (t.isEmpty) return obligatorio ? 'Campo requerido'.tr : null;
  if (t.length < min) return '{0} es muy corto'.trp([c]);
  if (t.length > max) return '{0} es muy largo (máx. {1})'.trp([c, max]);
  if (RegExp(r'\d').hasMatch(t)) return '{0} no puede llevar números'.trp([c]);
  if (!_letras.hasMatch(t)) {
    return 'Usa solo letras (sin símbolos ni espacios dobles)'.tr;
  }
  if (RegExp(r'(.)\1{2,}', caseSensitive: false).hasMatch(t)) {
    return 'Revisa cómo escribiste {0}'.trp([c]);
  }
  return null;
}

String? validarNombreCompleto(String? v) {
  final t = (v ?? '').trim();
  if (t.isEmpty) return 'Campo requerido'.tr;
  if (t.split(RegExp(r'\s+')).length < 2) return 'Escribe nombre y apellido'.tr;
  return validarNombre(t, campo: 'El nombre'.tr, max: 60);
}

String? validarCorreoInstitucional(String? v) {
  final t = (v ?? '').trim().toLowerCase();
  if (t.isEmpty) return 'Campo requerido'.tr;
  if (!RegExp(r'^[a-z0-9._%+-]{3,}@[a-z0-9.-]+\.[a-z]{2,}$').hasMatch(t)) {
    return 'Escribe un correo válido'.tr;
  }
  return null;
}

String? validarUsuario(String? v) {
  final t = (v ?? '').trim().toLowerCase();
  if (t.isEmpty) return 'Campo requerido'.tr;
  if (t.length < 4 || t.length > 20) return 'Entre 4 y 20 caracteres'.tr;
  if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(t)) {
    return 'Empieza con letra; solo minúsculas, números y _'.tr;
  }
  return null;
}

String capitalizar(String s) => s
    .trim()
    .split(RegExp(r'\s+'))
    .map((p) => p.isEmpty ? p : p[0].toUpperCase() + p.substring(1).toLowerCase())
    .join(' ');