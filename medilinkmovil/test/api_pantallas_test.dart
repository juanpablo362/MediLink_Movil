import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:medilinkmovil/app.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/core/api/resultados_api.dart';

import 'api_fixtures.dart';
import 'consulta_helpers.dart';

Future<void> pulsar(WidgetTester tester, String texto) async {
  final finder = find.text(texto);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> abrirReal(WidgetTester tester, SesionController sesion) async {
  await tester.pumpWidget(MedilinkApp(sesion: sesion));
  await pulsar(tester, 'Abrir con enlace');
  await tester.enterText(find.byKey(const Key('enlace')), tokenA);
  await consultarEnlace(tester, sesion);
}

void main() {
  testWidgets(
    'actualizar muestra un aviso cuando el laboratorio libera el estudio',
    (tester) async {
      final datos = resultadosFixture();
      final orden = (datos['ordenes'] as List).single as Map<String, Object?>;
      orden['estado'] = 'abierta';
      final sesion = SesionController(
        api: apiFixture(
          responder: (req) async {
            if (req.url.path.endsWith('/login')) {
              return jsonFixture({
                'accessToken': 'jwt-prueba',
                'expira': DateTime.now()
                    .add(const Duration(hours: 1))
                    .toIso8601String(),
              });
            }
            if (req.url.path.endsWith('/contacto')) return contactoFixture();
            return jsonFixture(datos);
          },
        ),
      );
      addTearDown(sesion.dispose);
      await tester.runAsync(
        () => sesion.entrarCuenta('paciente', 'clave-de-prueba'),
      );
      await tester.pumpWidget(MedilinkApp(sesion: sesion));
      await tester.pumpAndSettle();
      await pulsar(tester, 'Avisos');
      expect(find.text('Todo al día'), findsOneWidget);

      orden['estado'] = 'cerrada';
      await tester.runAsync(() => sesion.recargar());
      await tester.pumpAndSettle();
      expect(find.text('Tu resultado está listo'), findsOneWidget);
      expect(find.text('1 sin leer'), findsOneWidget);
      await pulsar(tester, 'Marcar como leídos');
      expect(find.text('0 sin leer'), findsOneWidget);
    },
  );

  testWidgets(
    'enlace, estudios, detalle y cuenta presentan los datos autorizados del servidor',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final sesion = SesionController(api: apiFixture());
      addTearDown(sesion.dispose);
      await abrirReal(tester, sesion);
      expect(find.text('Hola, Paciente'), findsOneWidget);
      expect(find.text('Hola, Andrea'), findsNothing);
      await pulsar(tester, 'Estudios');
      expect(find.text('1 estudio encontrado'), findsOneWidget);
      await pulsar(tester, 'Ver resultado');
      expect(find.text('informe-original.pdf'), findsOneWidget);
      expect(find.text('imagen-original.dcm'), findsOneWidget);
      expect(find.text('Consultar PDF'), findsOneWidget);
      expect(find.text('Ver imágenes del estudio'), findsOneWidget);
      expect(find.text('Fecha de registro'), findsNothing);
      expect(find.text('Dra. Elena Márquez'), findsNothing);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await pulsar(tester, 'Cuenta');
      expect(find.text('Paciente real de prueba'), findsOneWidget);
      expect(find.text('Paciente de demostración'), findsNothing);
      expect(find.text('Fecha de nacimiento'), findsNothing);
      expect(find.text('Laboratorio del servidor'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('la pantalla de imágenes descarga el adjunto DICOM real', (
    tester,
  ) async {
    final descarga = Completer<http.Response>();
    final solicitud = Completer<void>();
    var solicitado = false;
    final sesion = SesionController(
      api: apiFixture(
        responder: (req) async {
          if (req.url.path.endsWith('/contacto')) return contactoFixture();
          if (req.url.path.contains('/archivos/')) {
            solicitado = true;
            solicitud.complete();
            expect(req.url.path.endsWith('/dicom-real'), isTrue);
            return descarga.future;
          }
          return jsonFixture(resultadosFixture());
        },
      ),
    );
    addTearDown(sesion.dispose);
    await abrirReal(tester, sesion);
    await pulsar(tester, 'Estudios');
    await pulsar(tester, 'Ver resultado');
    await tester.ensureVisible(find.text('Ver imágenes del estudio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver imágenes del estudio'));
    await tester.pump();
    await tester.runAsync(
      () => solicitud.future.timeout(const Duration(seconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(solicitado, isTrue);
    expect(find.text('Imágenes del estudio'), findsOneWidget);
    expect(
      find.text('Ilustración simulada · Sin validez clínica'),
      findsNothing,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      descarga.complete(http.Response.bytes(dicomFixture(), 200));
      await Future<void>.delayed(Duration.zero);
    });
    await tester.pumpAndSettle();
  });
  testWidgets(
    'revocar el enlace al descargar limpia también las rutas abiertas',
    (tester) async {
      final sesion = SesionController(
        api: apiFixture(
          responder: (req) async => req.url.path.endsWith('/contacto')
              ? contactoFixture()
              : req.url.path.contains('/archivos/')
              ? http.Response('', 410)
              : jsonFixture(resultadosFixture()),
        ),
      );
      addTearDown(sesion.dispose);
      await abrirReal(tester, sesion);
      await pulsar(tester, 'Estudios');
      await pulsar(tester, 'Ver resultado');
      final e = sesion.repositorio
          .listar(pacienteId: sesion.paciente!.id)
          .single;
      await tester.runAsync(
        () => expectLater(
          sesion.archivo(e, e.pdfs.single),
          throwsA(isA<ErrorApi>()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Detalle del estudio'), findsNothing);
      expect(find.text('Paciente real de prueba'), findsNothing);
      expect(find.text('Abrir con enlace'), findsOneWidget);
    },
  );
  testWidgets('volver durante una carga no inicia una sesión tardía', (
    tester,
  ) async {
    final respuesta = Completer<http.Response>();
    final sesion = SesionController(
      api: apiFixture(
        responder: (req) async => req.url.path.endsWith('/contacto')
            ? contactoFixture()
            : respuesta.future,
      ),
    );
    addTearDown(sesion.dispose);
    await tester.pumpWidget(MedilinkApp(sesion: sesion));
    await pulsar(tester, 'Abrir con enlace');
    await tester.enterText(find.byKey(const Key('enlace')), tokenA);
    await tester.tap(find.text('Consultar resultados'));
    await tester.pump();
    expect(find.text('Consultando resultados…'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      respuesta.complete(jsonFixture(resultadosFixture()));
      await Future<void>.delayed(Duration.zero);
    });
    await tester.pumpAndSettle();
    expect(sesion.activa, isFalse);
    expect(find.text('Abrir con enlace'), findsOneWidget);
  });
}
