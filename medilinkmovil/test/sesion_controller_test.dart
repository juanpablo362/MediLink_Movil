import 'package:flutter_test/flutter_test.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';

import 'api_fixtures.dart';

void main() {
  test('una sesión vacía no activa una identidad', () {
    final sesion = SesionController();
    addTearDown(sesion.dispose);
    sesion.entrar('   ');
    expect(sesion.activa, isFalse);
    expect(sesion.paciente, isNull);
  });
  test('la demostración es explícita y salir elimina su identidad', () {
    final sesion = SesionController();
    addTearDown(sesion.dispose);
    sesion.entrar(' Roberto ');
    expect(sesion.paciente!.id, 'roberto');
    expect(sesion.esDemo, isTrue);
    sesion.cerrar();
    expect(sesion.activa, isFalse);
    expect(sesion.paciente, isNull);
    expect(sesion.expiracion, isNull);
  });
  test(
    'el acceso real no acepta los códigos ficticios como credenciales',
    () async {
      final sesion = SesionController(api: apiFixture());
      addTearDown(sesion.dispose);
      expect(await sesion.abrirEnlace('demo-andrea'), EstadoEnlace.invalido);
      expect(sesion.activa, isFalse);
    },
  );
}
