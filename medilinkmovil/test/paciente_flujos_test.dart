import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/app.dart';
import 'package:http/http.dart' as http;
import 'package:medilinkmovil/core/session/sesion_controller.dart';

import 'api_fixtures.dart';

Future<void> abrirDemo(WidgetTester tester) async {
  await tester.pumpWidget(const MedilinkApp());
  await tester.ensureVisible(find.text('Explorar demostración'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Explorar demostración'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'valida el acceso y recorre inicio, búsqueda, detalle y regreso',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MedilinkApp());
      await tester.ensureVisible(find.text('Entrar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entrar'));
      await tester.pumpAndSettle();
      expect(find.text('Escribe tu usuario.'), findsOneWidget);
      await tester.ensureVisible(find.text('Explorar demostración'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Explorar demostración'));
      await tester.pumpAndSettle();
      expect(find.text('Hola, Andrea.'), findsOneWidget);
      await tester.tap(find.text('Estudios'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('buscar-estudios')),
        'biometria',
      );
      await tester.pumpAndSettle();
      expect(find.text('1 estudio encontrado'), findsOneWidget);
      expect(find.text('Perfil de lípidos'), findsNothing);
      await tester.ensureVisible(find.text('Ver resultado'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver resultado'));
      await tester.pumpAndSettle();
      expect(find.text('Detalle del estudio'), findsOneWidget);
      expect(find.text('Andrea Salgado Núñez'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('1 estudio encontrado'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('los pendientes tienen seguimiento y no permiten consultar PDF', (
    tester,
  ) async {
    await abrirDemo(tester);
    await tester.tap(find.text('Estudios'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('En proceso 1'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Consultar estado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Consultar estado'));
    await tester.pumpAndSettle();
    expect(find.text('Tu estudio está en proceso'), findsOneWidget);
    expect(find.text('Consultar PDF de muestra'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el enlace vencido no expone el historial y se puede corregir', (
    tester,
  ) async {
    final sesion = SesionController(
      api: apiFixture(
        responder: (req) async => req.url.path.endsWith('/contacto')
            ? contactoFixture()
            : req.url.path.endsWith(tokenA)
            ? http.Response('', 410)
            : jsonFixture(resultadosFixture(nombre: 'Roberto')),
      ),
    );
    addTearDown(sesion.dispose);
    await tester.pumpWidget(MedilinkApp(sesion: sesion));
    await tester.ensureVisible(find.text('Abrir con enlace'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir con enlace'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('enlace')), tokenA);
    await tester.tap(find.text('Consultar resultados'));
    await tester.pumpAndSettle();
    expect(find.text('Este enlace ya venció'), findsOneWidget);
    expect(find.text('Tus estudios'), findsNothing);
    await tester.enterText(find.byKey(const Key('enlace')), tokenB);
    await tester.tap(find.text('Consultar resultados'));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Roberto.'), findsOneWidget);
    expect(find.text('Hola, Andrea.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('salir restablece la identidad y los avisos leídos', (
    tester,
  ) async {
    await abrirDemo(tester);
    await tester.tap(find.text('Avisos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Marcar como leídos'));
    await tester.pumpAndSettle();
    expect(find.text('0 sin leer'), findsOneWidget);
    await tester.tap(find.text('Cuenta'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();
    expect(find.text('Hola, Andrea.'), findsNothing);
    await tester.ensureVisible(find.text('Explorar demostración'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explorar demostración'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Avisos'));
    await tester.pumpAndSettle();
    expect(find.text('4 sin leer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('las cuatro pantallas caben a 360 px con texto ampliado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await abrirDemo(tester);
    expect(tester.takeException(), isNull);
    for (final texto in ['Estudios', 'Avisos', 'Cuenta', 'Inicio']) {
      await tester.tap(find.text(texto));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: texto);
    }
  });
}
