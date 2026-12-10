import 'package:flutter/foundation.dart';
import 'package:medilinkmovil/core/api/resultados_api.dart';
import 'package:medilinkmovil/core/session/paciente.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/data/informe_demo.dart';

class InformeViewModel extends ChangeNotifier {
  InformeViewModel(this._estudio, this._paciente, this._sesion)
    : _adjunto = _estudio.pdfs.firstOrNull {
    _pdf = _cargar();
  }

  final Estudio _estudio;
  final Paciente _paciente;
  final SesionController? _sesion;
  Adjunto? _adjunto;
  late Future<Uint8List> _pdf;

  Adjunto? get adjunto => _adjunto;
  Future<Uint8List> get pdf => _pdf;

  void seleccionar(Adjunto adjunto) {
    _adjunto = adjunto;
    recargar();
  }

  void recargar() {
    _pdf = _cargar();
    notifyListeners();
  }

  Future<Uint8List> _cargar() {
    if (!_estudio.origenApi) {
      return const InformeDemo().generar(_estudio, _paciente);
    }
    final adjunto = _adjunto;
    final sesion = _sesion;
    if (adjunto == null || sesion == null) {
      return Future.error(const ErrorApi('No hay un informe disponible.'));
    }
    return sesion.archivo(_estudio, adjunto);
  }
}
