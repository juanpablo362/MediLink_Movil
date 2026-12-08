import 'package:flutter/foundation.dart';
import 'package:medilinkmovil/core/api/resultados_api.dart';

class EnlaceCuentaViewModel extends ChangeNotifier {
  EnlaceCuentaViewModel(this._api);

  final ResultadosApi _api;
  bool _guardando = false;
  bool _descartado = false;
  String? _error;

  bool get guardando => _guardando;
  String? get error => _error;

  Future<String?> activar(
    String codigo,
    String usuario,
    String contrasena,
  ) async {
    if (_guardando) return null;
    _guardando = true;
    _error = null;
    notifyListeners();
    final nombre = usuario.trim();
    try {
      await _api.activar(codigo.trim(), nombre, contrasena);
      return nombre;
    } on ErrorApi catch (error) {
      _error = switch (error.estado) {
        404 => 'El código de activación no existe. Revisa que esté completo.',
        410 => 'El código venció o ya se usó. Contacta al laboratorio.',
        _ => error.mensaje,
      };
      return null;
    } finally {
      _guardando = false;
      if (!_descartado) notifyListeners();
    }
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
