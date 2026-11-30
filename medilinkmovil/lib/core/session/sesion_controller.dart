import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/session/paciente_demo.dart';

enum EstadoEnlace { valido, vencido, invalido }

/// Sesión del paciente solo en memoria. No guarda tokens ni datos clínicos.
class SesionController extends ChangeNotifier {
  String? _usuario;
  PacienteDemo? _paciente;
  DateTime? _expiracion;

  String? get usuario => _usuario;
  PacienteDemo? get paciente => _paciente;
  DateTime? get expiracion => _expiracion;

  bool get activa => _usuario != null;

  void entrar(String usuario) {
    final nombre = usuario.trim();
    if (nombre.isEmpty) {
      return;
    }
    _usuario = nombre;
    _paciente = nombre.toLowerCase() == 'roberto'
        ? PacienteDemo.roberto
        : PacienteDemo.andrea;
    _expiracion = null;
    notifyListeners();
  }

  /// Simula resolver un enlace; la autorización real pertenece a la futura API.
  EstadoEnlace abrirEnlace(String entrada) {
    var token = entrada.trim();
    final uri = Uri.tryParse(token);
    if (uri != null && uri.hasScheme) {
      if (!['http', 'https'].contains(uri.scheme) ||
          uri.pathSegments.length != 2 ||
          uri.pathSegments.first != 'r') {
        return EstadoEnlace.invalido;
      }
      token = uri.pathSegments.last;
    }
    if (token == 'demo-vencido') return EstadoEnlace.vencido;
    final paciente = switch (token) {
      'demo-andrea' => PacienteDemo.andrea,
      'demo-roberto' => PacienteDemo.roberto,
      _ => null,
    };
    if (paciente == null) return EstadoEnlace.invalido;
    _paciente = paciente;
    _usuario = paciente.id;
    _expiracion = DateTime.now().add(const Duration(days: 5));
    notifyListeners();
    return EstadoEnlace.valido;
  }

  void cerrar() {
    _usuario = null;
    _paciente = null;
    _expiracion = null;
    notifyListeners();
  }
}
