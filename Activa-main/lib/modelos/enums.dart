import '../nucleo/utilidades/traducciones.dart';

enum Rol { admin, instructor, alumno }

enum EstadoInscripcion { activa, cancelada, finalizada }

enum TipoAviso { informativo, cambioHorario, cancelacion, recordatorio }

enum Dia { lunes, martes, miercoles, jueves, viernes }

extension DiaX on Dia {
  String get corto => {
    Dia.lunes: 'Lun'.tr,
    Dia.martes: 'Mar'.tr,
    Dia.miercoles: 'Mié'.tr,
    Dia.jueves: 'Jue'.tr,
    Dia.viernes: 'Vie'.tr,
  }[this]!;
}

extension DiaW on Dia {
  int get weekday => index + 1; // lunes=1 ... viernes=5 (igual que DateTime)
}

extension TipoAvisoX on TipoAviso {
  String get etiqueta => switch (this) {
    TipoAviso.informativo => 'Informativo'.tr,
    TipoAviso.cambioHorario => 'Cambio de horario'.tr,
    TipoAviso.cancelacion => 'Cancelación'.tr,
    TipoAviso.recordatorio => 'Recordatorio'.tr,
  };
}
