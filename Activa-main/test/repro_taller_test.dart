import 'dart:convert';
import 'dart:typed_data';

import 'package:activa/datos/almacen_cuentas.dart';
import 'package:activa/datos/estado_app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('repro: editar taller con foto', () async {
    await Supabase.initialize(
      url: 'https://xxfasklvsoqvhfkhevxf.supabase.co',
      anonKey: 'sb_publishable_-hS0MGHlpe3_5JjnIrvN9A_v1Vk6hua',
    );
    final almacen = await AlmacenCuentas.cargar();
    final estado = EstadoApp(almacen);
    await estado.cargar();

    final original = estado.tallerPorId(21);
    print('taller original: ${original.nombre}, foto=${original.foto?.length}');

    final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
    );
    final nuevo = original.copyWith(foto: Uint8List.fromList(png));
    final guardado = await estado.guardarTaller(nuevo);
    print('resultado: ${guardado == null ? 'NULL (falló)' : 'OK id=${guardado.id} foto=${guardado.foto?.length}'}');

    final fila = await Supabase.instance.client
        .from('talleres')
        .select('id,nombre,foto')
        .eq('id', 21)
        .single();
    print('fila despues: $fila');

    expect(guardado, isNotNull);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
