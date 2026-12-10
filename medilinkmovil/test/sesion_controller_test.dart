import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';

import 'api_fixtures.dart';

void main() {
  test(
    'el acceso de paciente valida credenciales y utiliza el token de cuenta',
    () async {
      final solicitudes = <String>[];
      final expira = DateTime.now().add(const Duration(minutes: 30));
      final sesion = SesionController(
        api: apiFixture(
          responder: (req) async {
            solicitudes.add(req.url.path);
            if (req.url.path.endsWith('/login')) {
              final datos = jsonDecode(req.body) as Map<String, dynamic>;
              expect(datos['tipo'], 'paciente');
              if (datos['contrasena'] == 'incorrecta') {
                return jsonFixture({}, 401);
              }
              return jsonFixture({
                'accessToken': 'jwt-de-prueba',
                'expira': expira.toIso8601String(),
              });
            }
            if (req.url.path.endsWith('/contacto')) return contactoFixture();
            expect(req.headers['authorization'], 'Bearer jwt-de-prueba');
            if (req.url.path.endsWith('/logout')) return jsonFixture('', 204);
            return jsonFixture({...resultadosFixture(), 'expira': null});
          },
        ),
      );
      addTearDown(sesion.dispose);
      expect(
        await sesion.entrarCuenta('paciente', 'incorrecta'),
        EstadoEnlace.invalido,
      );
      expect(sesion.activa, isFalse);
      expect(
        await sesion.entrarCuenta('paciente', 'correcta'),
        EstadoEnlace.valido,
      );
      expect(sesion.esCuenta, isTrue);
      expect(sesion.expiracion, expira);
      expect(solicitudes, contains('/api/v1/resultados/cuenta'));
      sesion.cerrar();
      await Future<void>.delayed(Duration.zero);
      expect(sesion.activa, isFalse);
      expect(solicitudes, contains('/api/v1/auth/logout'));
    },
  );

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
