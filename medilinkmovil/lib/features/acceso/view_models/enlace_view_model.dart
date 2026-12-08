import 'package:flutter/foundation.dart';
import 'package:medilinkmovil/core/api/resultados_api.dart';
import 'package:medilinkmovil/core/session/sesion_controller.dart';

class EnlaceViewModel extends ChangeNotifier {
  EnlaceViewModel(this._sesion);

  final SesionController _sesion;
  EstadoEnlace? _estado;
  ContactoLaboratorio? _contacto;
  bool _cargando = false;
  int _intento = 0;

  EstadoEnlace? get estado => _estado;
  ContactoLaboratorio? get contacto => _contacto;
  bool get cargando => _cargando;
  String? get error => _sesion.error;

  Future<void> abrir(String entrada) async {
    if (_cargando) return;
    final intento = ++_intento;
    _cargando = true;
    _estado = null;
    _contacto = null;
    notifyListeners();

    final estado = await _sesion.abrirEnlace(entrada);
    if (intento != _intento) return;
    _cargando = false;
    _estado = estado;
    notifyListeners();

    if (estado == EstadoEnlace.valido || estado == EstadoEnlace.cancelado) {
      return;
    }
    try {
      final contacto = await _sesion.api.contacto();
      if (intento != _intento) return;
      _contacto = contacto;
      notifyListeners();
    } on ErrorApi {
      // El contacto es opcional cuando falla la consulta del enlace.
    }
  }

  @override
  void dispose() {
    _intento++;
    if (_cargando && !_sesion.activa) _sesion.cancelarConsulta();
    super.dispose();
  }
}
