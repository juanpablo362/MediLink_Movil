import 'package:flutter/foundation.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/data/estudios_repositorio.dart';

class EstudiosViewModel extends ChangeNotifier {
  EstudiosViewModel({EstadoEstudio? filtroInicial}) : _filtro = filtroInicial;

  EstadoEstudio? _filtro;
  String _consulta = '';

  EstadoEstudio? get filtro => _filtro;

  List<Estudio> visibles(EstudiosRepositorio repositorio, String pacienteId) =>
      repositorio.listar(
        pacienteId: pacienteId,
        estado: _filtro,
        consulta: _consulta,
      );

  int cantidad(
    EstudiosRepositorio repositorio,
    String pacienteId,
    EstadoEstudio? estado,
  ) => repositorio.listar(pacienteId: pacienteId, estado: estado).length;

  void buscar(String consulta) {
    if (_consulta == consulta) return;
    _consulta = consulta;
    notifyListeners();
  }

  void filtrar(EstadoEstudio? estado) {
    if (_filtro == estado) return;
    _filtro = estado;
    notifyListeners();
  }
}
