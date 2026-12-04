import 'package:flutter_test/flutter_test.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/data/estudios_repositorio.dart';

void main() {
  test('cada identidad consulta solamente sus propios estudios', () {
    const repositorio = EstudiosRepositorio();
    for (final id in ['andrea', 'roberto']) {
      final estudios = repositorio.listar(pacienteId: id);
      expect(estudios, isNotEmpty);
      expect(estudios.every((e) => e.pacienteId == id), isTrue);
    }
    expect(repositorio.listar(pacienteId: 'inexistente'), isEmpty);
  });
  test('la búsqueda ignora acentos, espacios y mayúsculas', () {
    const repositorio = EstudiosRepositorio();
    expect(
      repositorio.listar(consulta: '  BIOMETRIA  ').single.id,
      'bh-andrea',
    );
    expect(repositorio.listar(consulta: 'marquez'), hasLength(3));
    expect(repositorio.listar(consulta: 'ML-01052').single.disponible, isFalse);
    expect(repositorio.listar(consulta: 'sin coincidencias'), isEmpty);
  });
  test('el filtro por estado no pierde ítems', () {
    const repositorio = EstudiosRepositorio();

    final todos = repositorio.listar();
    final listas = repositorio.listar(estado: EstadoEstudio.lista);
    final enProceso = repositorio.listar(estado: EstadoEstudio.enProceso);

    expect(listas.length + enProceso.length, todos.length);
    expect({
      ...listas.map((estudio) => estudio.folio),
      ...enProceso.map((estudio) => estudio.folio),
    }, todos.map((estudio) => estudio.folio).toSet());
  });
}
