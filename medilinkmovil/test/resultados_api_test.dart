import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:medilinkmovil/core/api/resultados_api.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';

import 'api_fixtures.dart';

void main() {
  test('la cuenta muestra órdenes abiertas sin exponer sus adjuntos', () async {
    final expira = DateTime.now().add(const Duration(minutes: 30));
    final datos = resultadosFixture();
    final orden = (datos['ordenes'] as List).single as Map<String, Object?>;
    final api = apiFixture(
      responder: (req) async {
        expect(req.url.path, '/api/v1/resultados/cuenta');
        expect(req.url.queryParameters['incluirPendientes'], 'true');
        expect(req.headers['authorization'], 'Bearer jwt-de-prueba');
        return jsonFixture(datos);
      },
    );
    addTearDown(api.close);

    orden['estado'] = 'abierta';
    final pendientes = await api.resolver(
      'jwt-de-prueba',
      'paciente',
      sesionExpira: expira,
    );
    expect(pendientes.estudios.single.estado, EstadoEstudio.enProceso);
    expect(pendientes.estudios.single.adjuntos, isEmpty);

    orden['estado'] = 'cerrada';
    final liberados = await api.resolver(
      'jwt-de-prueba',
      'paciente',
      sesionExpira: expira,
    );
    expect(liberados.estudios.single.estado, EstadoEstudio.lista);
    expect(liberados.estudios.single.adjuntos, hasLength(2));
  });

  test('rechaza archivos demasiado grandes antes de descargarlos y firmas incorrectas', () async {
    var peticiones = 0;
    final api = apiFixture(
      responder: (_) async {
        peticiones++;
        return http.Response('<html>error de servidor</html>', 200);
      },
    );
    addTearDown(api.close);
    await expectLater(
      api.archivo(
        tokenA,
        const Adjunto(
          id: 'grande',
          nombre: 'grande.pdf',
          tipo: 'pdf',
          tamano: ResultadosApi.maxArchivo + 1,
        ),
      ),
      throwsA(isA<ErrorApi>()),
    );
    expect(peticiones, 0);
    await expectLater(
      api.archivo(
        tokenA,
        const Adjunto(
          id: 'incorrecto',
          nombre: 'informe.pdf',
          tipo: 'pdf',
          tamano: 10,
        ),
      ),
      throwsA(isA<ErrorApi>()),
    );
    expect(peticiones, 1);
  });
  test(
    'una actualización fallida conserva los datos reales y permite reintentar',
    () async {
      var estado = 200;
      final sesion = SesionController(
        api: apiFixture(
          responder: (req) async => req.url.path.endsWith('/contacto')
              ? contactoFixture()
              : estado == 200
              ? jsonFixture(resultadosFixture())
              : http.Response('', estado),
        ),
      );
      addTearDown(sesion.dispose);
      await sesion.abrirEnlace(tokenA);
      estado = 503;
      await sesion.recargar();
      expect(sesion.activa, isTrue);
      expect(sesion.esDemo, isFalse);
      expect(
        sesion.repositorio
            .listar(pacienteId: sesion.paciente!.id)
            .single
            .nombre,
        'Biometría del servidor',
      );
      expect(sesion.errorActualizacion, isNotNull);
      estado = 200;
      await sesion.recargar();
      expect(sesion.errorActualizacion, isNull);
      estado = 410;
      await sesion.recargar();
      expect(sesion.activa, isFalse);
      expect(sesion.repositorio.listar(), isEmpty);
    },
  );
  test(
    'extrae tokens sin usar el origen ni la ruta de descarga del enlace pegado',
    () {
      expect(tokenDelEnlace('https://portal.example/r/$tokenA'), tokenA);
      expect(tokenDelEnlace('https://portal.example/#/r/$tokenA'), tokenA);
      expect(
        tokenDelEnlace('https://portal.example/api/v1/resultados/$tokenA'),
        tokenA,
      );
      for (final invalido in [
        '',
        'demo-andrea',
        'javascript:$tokenA',
        'https://portal.example/otro/$tokenA',
      ]) {
        expect(() => tokenDelEnlace(invalido), throwsA(isA<ErrorApi>()));
      }
    },
  );
  test(
    'consulta resultados originales y no inventa datos de cuenta ni médico',
    () async {
      final sesion = SesionController(api: apiFixture());
      addTearDown(sesion.dispose);
      expect(
        await sesion.abrirEnlace('https://otro-origen.example/r/$tokenA'),
        EstadoEnlace.valido,
      );
      expect(sesion.esDemo, isFalse);
      expect(sesion.paciente!.nombreCompleto, 'Paciente real de prueba');
      expect(sesion.paciente!.correo, isEmpty);
      expect(sesion.paciente!.nacimiento, isEmpty);
      final e = sesion.repositorio
          .listar(pacienteId: sesion.paciente!.id)
          .single;
      expect(e.folio, 'ML-00042');
      expect(e.medico, isEmpty);
      expect(e.fecha, isEmpty);
      expect(e.pdfs.single.id, 'pdf-real');
      expect(e.imagenes.single.id, 'dicom-real');
      expect(sesion.contacto!.nombre, 'Laboratorio del servidor');
    },
  );
  for (final estado in [404, 410, 429, 500]) {
    test(
      'la respuesta $estado no abre una sesión ni carga datos de demostración',
      () async {
        final api = apiFixture(
          responder: (req) async => req.url.path.endsWith('/contacto')
              ? contactoFixture()
              : http.Response('', estado),
        );
        final sesion = SesionController(api: api);
        addTearDown(sesion.dispose);
        expect(
          await sesion.abrirEnlace(tokenA),
          estado == 410
              ? EstadoEnlace.vencido
              : estado == 404
              ? EstadoEnlace.invalido
              : EstadoEnlace.error,
        );
        expect(sesion.activa, isFalse);
        expect(sesion.repositorio.listar(), isEmpty);
      },
    );
  }
  test('un fallo de red produce un error recuperable', () async {
    final sesion = SesionController(
      api: apiFixture(responder: (_) async => throw TimeoutException('test')),
    );
    addTearDown(sesion.dispose);
    expect(await sesion.abrirEnlace(tokenA), EstadoEnlace.error);
    expect(sesion.activa, isFalse);
  });
  test('si el contacto falla conserva los resultados reales sin contactos ficticios', () async {
    final sesion = SesionController(
      api: apiFixture(
        responder: (req) async => req.url.path.endsWith('/contacto')
            ? http.Response('', 503)
            : jsonFixture(resultadosFixture()),
      ),
    );
    addTearDown(sesion.dispose);
    expect(await sesion.abrirEnlace(tokenA), EstadoEnlace.valido);
    expect(sesion.contacto, isNull);
  });
  test('ignora resultados tardíos de un enlace cuando se abre otro', () async {
    final anterior = Completer<http.Response>();
    final sesion = SesionController(
      api: apiFixture(
        responder: (req) async {
          if (req.url.path.endsWith('/contacto')) return contactoFixture();
          if (req.url.path.endsWith(tokenA)) return anterior.future;
          return jsonFixture(resultadosFixture(nombre: 'Segundo paciente'));
        },
      ),
    );
    addTearDown(sesion.dispose);
    final primera = sesion.abrirEnlace(tokenA);
    expect(await sesion.abrirEnlace(tokenB), EstadoEnlace.valido);
    anterior.complete(
      jsonFixture(resultadosFixture(nombre: 'Primer paciente')),
    );
    expect(await primera, EstadoEnlace.cancelado);
    expect(sesion.paciente!.nombreCompleto, 'Segundo paciente');
  });
  test('una revocación al descargar borra la sesión y los datos', () async {
    final sesion = SesionController(
      api: apiFixture(
        responder: (req) async {
          if (req.url.path.endsWith('/contacto')) return contactoFixture();
          if (req.url.path.contains('/archivos/')) {
            return http.Response('', 410);
          }
          return jsonFixture(resultadosFixture());
        },
      ),
    );
    addTearDown(sesion.dispose);
    await sesion.abrirEnlace(tokenA);
    final revision = sesion.revision;
    final e = sesion.repositorio.listar(pacienteId: sesion.paciente!.id).single;
    await expectLater(
      sesion.archivo(e, e.pdfs.single),
      throwsA(isA<ErrorApi>()),
    );
    expect(sesion.activa, isFalse);
    expect(sesion.revision, greaterThan(revision));
    expect(sesion.repositorio.listar(), isEmpty);
  });
  test('recupera exactamente el PDF autorizado y conserva su nombre', () async {
    final original = utf8.encode(
      '%PDF-1.4\narchivo original del servidor\n%%EOF',
    );
    final sesion = SesionController(
      api: apiFixture(
        responder: (req) async {
          if (req.url.path.endsWith('/contacto')) return contactoFixture();
          if (req.url.path.contains('/archivos/')) {
            expect(req.url.host, 'api.example.test');
            expect(
              req.url.path,
              '/api/v1/resultados/$tokenA/archivos/pdf-real',
            );
            return http.Response.bytes(original, 200);
          }
          return jsonFixture(resultadosFixture());
        },
      ),
    );
    addTearDown(sesion.dispose);
    await sesion.abrirEnlace(tokenA);
    final e = sesion.repositorio.listar(pacienteId: sesion.paciente!.id).single;
    expect(await sesion.archivo(e, e.pdfs.single), original);
    expect(e.pdfs.single.nombreSeguro, 'informe-original.pdf');
  });
  test('descarta una descarga que termina después de salir', () async {
    final descarga = Completer<http.Response>();
    final sesion = SesionController(
      api: apiFixture(
        responder: (req) async => req.url.path.endsWith('/contacto')
            ? contactoFixture()
            : req.url.path.contains('/archivos/')
            ? descarga.future
            : jsonFixture(resultadosFixture()),
      ),
    );
    addTearDown(sesion.dispose);
    await sesion.abrirEnlace(tokenA);
    final e = sesion.repositorio.listar(pacienteId: sesion.paciente!.id).single;
    final futura = sesion.archivo(e, e.pdfs.single);
    sesion.cerrar();
    final comprobacion = expectLater(futura, throwsA(isA<ErrorApi>()));
    descarga.complete(http.Response('%PDF-1.4\noriginal', 200));
    await comprobacion;
    expect(sesion.activa, isFalse);
  });
}
