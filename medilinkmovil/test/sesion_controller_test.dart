import 'package:flutter_test/flutter_test.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';

void main() {
  test('una sesión vacía no activa una identidad', () {
    final sesion = SesionController();
    addTearDown(sesion.dispose);
    sesion.entrar('   ');
    expect(sesion.activa, isFalse);
    expect(sesion.paciente, isNull);
  });
  test(
    'el acceso selecciona la identidad de demostración y salir la elimina',
    () {
      final sesion = SesionController();
      addTearDown(sesion.dispose);
      sesion.entrar(' Roberto ');
      expect(sesion.paciente!.id, 'roberto');
      sesion.cerrar();
      expect(sesion.activa, isFalse);
      expect(sesion.paciente, isNull);
      expect(sesion.expiracion, isNull);
    },
  );
  test('un enlace válido abre el paciente indicado y asigna su vigencia', () {
    final sesion = SesionController();
    addTearDown(sesion.dispose);
    expect(
      sesion.abrirEnlace('https://medilink.example/r/demo-roberto'),
      EstadoEnlace.valido,
    );
    expect(sesion.paciente!.id, 'roberto');
    expect(sesion.expiracion!.isAfter(DateTime.now()), isTrue);
  });
  for (final entrada in [
    'demo-vencido',
    'desconocido',
    'https://ejemplo.com/otro/demo-andrea',
    'javascript:demo-andrea',
    '',
  ]) {
    test('el enlace $entrada no crea una sesión', () {
      final sesion = SesionController();
      addTearDown(sesion.dispose);
      expect(
        sesion.abrirEnlace(entrada),
        entrada == 'demo-vencido'
            ? EstadoEnlace.vencido
            : EstadoEnlace.invalido,
      );
      expect(sesion.activa, isFalse);
      expect(sesion.paciente, isNull);
    });
  }
}
