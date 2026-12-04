import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:medilinkmovil/core/session/paciente_demo.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/data/estudios_repositorio.dart';
import 'package:medilinkmovil/features/estudios/data/informe_demo.dart';

void main() {
  const repo = EstudiosRepositorio();
  const servicio = InformeDemo();
  test('genera un PDF exportable para un estudio disponible propio', () async {
    final bytes = await servicio.generar(
      repo.listar().first,
      PacienteDemo.andrea,
    );
    expect(ascii.decode(bytes.take(5).toList()), '%PDF-');
    expect(bytes.length, greaterThan(1000));
    expect(latin1.decode(bytes).trimRight(), endsWith('%%EOF'));
  });
  test('rechaza la exportación de un estudio en proceso', () async {
    final pendiente = repo.listar(estado: EstadoEstudio.enProceso).first;
    await expectLater(
      servicio.generar(pendiente, PacienteDemo.andrea),
      throwsStateError,
    );
  });
  test('rechaza exportar el estudio de otra identidad', () async {
    await expectLater(
      servicio.generar(repo.listar().first, PacienteDemo.roberto),
      throwsStateError,
    );
  });
  test('no presenta un PDF ficticio como un archivo DICOM', () async {
    final imagen = repo
        .listar(pacienteId: 'roberto')
        .firstWhere((e) => e.esImagen && e.disponible);
    await expectLater(
      servicio.generar(imagen, PacienteDemo.roberto),
      throwsStateError,
    );
  });
}
