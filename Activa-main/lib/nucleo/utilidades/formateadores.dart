import 'traducciones.dart';

/// "30 de noviembre de 2026" / "November 30, 2026" / "30 novembre 2026"
String fechaLarga(DateTime d) => switch (Idioma.actual) {
  'en' => '${nombreMes(d.month)} ${d.day}, ${d.year}',
  'fr' => '${d.day} ${nombreMes(d.month)} ${d.year}',
  _ => '${d.day} de ${nombreMes(d.month)} de ${d.year}',
};

String tiempoRelativo(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 60) {
    return 'Hace {0} min'.trp([diff.inMinutes.clamp(1, 59)]);
  }
  if (diff.inHours < 24) {
    return diff.inHours == 1
        ? 'Hace 1 hora'.tr
        : 'Hace {0} horas'.trp([diff.inHours]);
  }
  if (diff.inDays == 1) return 'Ayer'.tr;
  return 'Hace {0} días'.trp([diff.inDays]);
}

bool esNuevo(DateTime d) => DateTime.now().difference(d).inHours < 24;

String inicialesDe(String nombre) {
  final n = nombre.trim();
  return n.substring(0, n.length < 3 ? n.length : 3).toUpperCase();
}

String diaNombre(DateTime d) => nombreDiaSemana(d.weekday);

String fechaIso(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

bool mismoDia(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String fechaConDia(DateTime d) {
  final n = diaNombre(d);
  final dia = '${n[0].toUpperCase()}${n.substring(1)}';
  return switch (Idioma.actual) {
    'en' => '$dia, ${nombreMes(d.month)} ${d.day}',
    'fr' => '$dia ${d.day} ${nombreMes(d.month)}',
    _ => '$dia ${d.day} de ${nombreMes(d.month)}',
  };
}

String iniciales(String nombre, String apellido) {
  final a = nombre.trim().isEmpty ? '' : nombre.trim()[0];
  final b = apellido.trim().isEmpty ? '' : apellido.trim()[0];
  return '$a$b'.toUpperCase();
}
