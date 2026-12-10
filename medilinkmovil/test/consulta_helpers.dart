import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';

/// Las respuestas HTTP simuladas completan sus streams en el bucle real.
/// Espera la finalización de la consulta antes de asentar las animaciones.
Future<void> consultarEnlace(
  WidgetTester tester,
  SesionController sesion,
) async {
  await tester.ensureVisible(find.text('Consultar resultados'));
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final termino = Completer<void>();
    void escuchar() {
      if (!sesion.cargando && !termino.isCompleted) termino.complete();
    }

    sesion.addListener(escuchar);
    try {
      await tester.tap(find.text('Consultar resultados'));
      await termino.future.timeout(const Duration(seconds: 5));
    } finally {
      sesion.removeListener(escuchar);
    }
  });
  await tester.pumpAndSettle();
}
