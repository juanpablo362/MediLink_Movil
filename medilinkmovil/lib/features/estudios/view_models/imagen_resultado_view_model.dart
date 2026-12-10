import 'package:flutter/foundation.dart';
import 'package:medilinkmovil/core/api/resultados_api.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';
import 'package:medilinkmovil/features/estudios/data/dicom_archivo.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';

Uint8List _pintar(({DicomArchivo archivo, int frame, bool invertir}) entrada) =>
    entrada.archivo.png(entrada.frame, invertir: entrada.invertir);

class ImagenResultadoViewModel extends ChangeNotifier {
  ImagenResultadoViewModel(this._estudio, this._sesion)
    : _adjunto = _estudio.imagenes.first;

  final Estudio _estudio;
  final SesionController _sesion;
  Adjunto _adjunto;
  late Future<Uint8List> _original;
  Future<Uint8List>? _imagen;
  DicomArchivo? _dicom;
  String? _error;
  bool _cargando = true;
  bool _invertido = false;
  int _frame = 0;
  int _seleccionFrame = 0;
  int _peticion = 0;

  Adjunto get adjunto => _adjunto;
  Future<Uint8List> get original => _original;
  Future<Uint8List>? get imagen => _imagen;
  DicomArchivo? get dicom => _dicom;
  String? get error => _error;
  bool get cargando => _cargando;
  bool get invertido => _invertido;
  int get frame => _frame;
  int get seleccionFrame => _seleccionFrame;

  Future<void> cargar({Adjunto? adjunto}) async {
    final peticion = ++_peticion;
    _adjunto = adjunto ?? _adjunto;
    _cargando = true;
    _error = null;
    _dicom = null;
    _imagen = null;
    _frame = 0;
    _seleccionFrame = 0;
    _invertido = false;
    _original = _sesion.archivo(_estudio, _adjunto);
    notifyListeners();

    try {
      final bytes = await _original;
      if (peticion != _peticion) return;
      _dicom = DicomArchivo.leer(bytes);
      _renderizar();
    } catch (e) {
      if (peticion != _peticion) return;
      _error = switch (e) {
        ErrorApi(:final mensaje) => mensaje,
        DicomNoCompatible(:final mensaje) => mensaje,
        _ => 'No pudimos abrir la imagen. Vuelve a intentar.',
      };
    } finally {
      if (peticion == _peticion) {
        _cargando = false;
        notifyListeners();
      }
    }
  }

  void invertir() {
    _invertido = !_invertido;
    _renderizar();
    notifyListeners();
  }

  void seleccionarFrame(int frame) {
    _seleccionFrame = frame;
    notifyListeners();
  }

  void confirmarFrame() {
    _frame = _seleccionFrame;
    _renderizar();
    notifyListeners();
  }

  void _renderizar() {
    final dicom = _dicom;
    if (dicom == null) return;
    _imagen = compute(_pintar, (
      archivo: dicom,
      frame: _frame,
      invertir: _invertido,
    ));
  }

  @override
  void dispose() {
    _peticion++;
    super.dispose();
  }
}
