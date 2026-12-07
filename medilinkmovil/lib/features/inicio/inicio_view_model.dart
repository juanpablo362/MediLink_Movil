import 'package:medilinkmovil/core/session/paciente.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/data/estudios_repositorio.dart';

class InicioViewModel {
  InicioViewModel(Paciente paciente, EstudiosRepositorio repositorio)
    : nombre = paciente.nombre.trim().split(RegExp(r'\s+')).first,
      esDemo = paciente.esDemo,
      disponibles = repositorio.listar(
        pacienteId: paciente.id,
        estado: EstadoEstudio.lista,
      ),
      pendientes = repositorio.listar(
        pacienteId: paciente.id,
        estado: EstadoEstudio.enProceso,
      );

  final String nombre;
  final bool esDemo;
  final List<Estudio> disponibles;
  final List<Estudio> pendientes;
}
