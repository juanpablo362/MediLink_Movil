import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:medilinkmovil/core/api/api_config.dart';
import 'package:medilinkmovil/core/api/resultados_api.dart';
import 'package:medilinkmovil/core/session/paciente.dart';
import 'package:medilinkmovil/core/session/paciente_demo.dart';
import 'package:medilinkmovil/features/estudios/data/estudio.dart';
import 'package:medilinkmovil/features/estudios/data/estudios_repositorio.dart';

enum EstadoEnlace { valido, vencido, invalido, error, cancelado }

/// El enlace y sus resultados viven únicamente en memoria durante esta sesión.
class SesionController extends ChangeNotifier {
  SesionController({this._api});
  ResultadosApi? _api;
  ResultadosApi get api => _api ??= ResultadosApi(baseUrl: ApiConfig.baseUrl);
  Paciente? _paciente;
  String? _usuario;
  String? _token;
  DateTime? _expiracion;
  DateTime? _cuentaExpira;
  Future<void>? _cerrandoCuenta;
  ContactoLaboratorio? contacto;
  EstudiosRepositorio _repositorio = const EstudiosRepositorio();
  Timer? _vencimiento;
  int _intento = 0;
  int revision = 0;
  bool cargando = false;
  bool actualizando = false;
  String? error;
  String? errorActualizacion;
  bool _destruida = false;

  String? get usuario => _usuario;
  Paciente? get paciente => _paciente;
  DateTime? get expiracion => _expiracion;
  bool get activa => _paciente != null;
  bool get esDemo => _paciente?.esDemo ?? false;
  bool get esCuenta => _cuentaExpira != null;
  EstudiosRepositorio get repositorio => _repositorio;

  void entrar(String usuario) {
    final nombre = usuario.trim();
    if (nombre.isEmpty) return;
    _limpiar();
    error = null;
    _usuario = nombre;
    _paciente = nombre.toLowerCase() == 'roberto'
        ? PacienteDemo.roberto
        : PacienteDemo.andrea;
    _repositorio = const EstudiosRepositorio();
    revision++;
    notifyListeners();
  }

  Future<EstadoEnlace> abrirEnlace(String entrada) =>
      _abrir(() async => (token: tokenDelEnlace(entrada), expira: null));

  Future<EstadoEnlace> entrarCuenta(String usuario, String contrasena) =>
      _abrir(() async {
        await _cerrandoCuenta;
        return api.acceso(usuario, contrasena);
      });

  Future<EstadoEnlace> _abrir(
    Future<({String token, DateTime? expira})> Function() credencial,
  ) async {
    _limpiar();
    final intento = _intento;
    cargando = true;
    error = null;
    notifyListeners();
    try {
      final acceso = await credencial();
      if (_destruida || intento != _intento) return EstadoEnlace.cancelado;
      final contactoFuture = api.contacto().then<ContactoLaboratorio?>(
        (c) => c,
        onError: (Object _) => null,
      );
      final result = await api.resolver(
        acceso.token,
        'api-$intento',
        sesionExpira: acceso.expira,
      );
      final datosContacto = await contactoFuture;
      if (_destruida || intento != _intento) return EstadoEnlace.cancelado;
      if (!result.expira.isAfter(DateTime.now())) {
        throw const ErrorApi('Este enlace ya venció.', estado: 410);
      }
      _token = acceso.token;
      _cuentaExpira = acceso.expira;
      _paciente = Paciente(id: 'api-$intento', nombre: result.nombre);
      _usuario = result.nombre;
      _expiracion = result.expira;
      _repositorio = EstudiosRepositorio.remoto(result.estudios);
      contacto = datosContacto;
      _programarVencimiento();
      revision++;
      return EstadoEnlace.valido;
    } on ErrorApi catch (e) {
      if (_destruida || intento != _intento) return EstadoEnlace.cancelado;
      error = e.mensaje;
      return e.estado == 410
          ? EstadoEnlace.vencido
          : e.accesoInvalido
          ? EstadoEnlace.invalido
          : EstadoEnlace.error;
    } catch (_) {
      if (_destruida || intento != _intento) return EstadoEnlace.cancelado;
      error = 'No pudimos conectar con tu laboratorio. Revisa la conexión y vuelve a intentar.';
      return EstadoEnlace.error;
    } finally {
      if (!_destruida && intento == _intento) {
        cargando = false;
        notifyListeners();
      }
    }
  }

  Future<void> registrarDispositivoPush(String fid) async {
    if (!esCuenta || _token == null) {
      throw const ErrorApi(
        'Inicia sesión con tu cuenta para activar las notificaciones.',
      );
    }
    await api.registrarDispositivoPush(_token!, fid);
  }

  Future<void> recargar() async {
    if (esDemo || !activa || actualizando) return;
    try {
      _comprobarVigencia();
    } on ErrorApi {
      return;
    }
    final intento = _intento;
    actualizando = true;
    errorActualizacion = null;
    notifyListeners();
    try {
      final c = api.contacto().then<ContactoLaboratorio?>(
        (v) => v,
        onError: (Object _) => contacto,
      );
      final result = await api.resolver(
        _token!,
        _paciente!.id,
        sesionExpira: _cuentaExpira,
      );
      final nuevoContacto = await c;
      if (_destruida || intento != _intento) return;
      _paciente = Paciente(id: _paciente!.id, nombre: result.nombre);
      _expiracion = result.expira;
      _repositorio = EstudiosRepositorio.remoto(result.estudios);
      contacto = nuevoContacto;
      _programarVencimiento();
    } on ErrorApi catch (e) {
      if (!_destruida && intento == _intento) {
        if (e.accesoInvalido) {
          _invalidar(e.mensaje);
        } else {
          errorActualizacion = e.mensaje;
        }
      }
    } catch (_) {
      if (!_destruida && intento == _intento) {
        errorActualizacion =
            'No pudimos actualizar tus resultados. Vuelve a intentar.';
      }
    } finally {
      if (!_destruida && intento == _intento) {
        actualizando = false;
        notifyListeners();
      }
    }
  }

  Future<Uint8List> archivo(Estudio estudio, Adjunto adjunto) async {
    _comprobarVigencia();
    final autorizados = _repositorio
        .listar(pacienteId: _paciente!.id)
        .where((e) => e.id == estudio.id);
    if (autorizados.isEmpty ||
        !autorizados.first.adjuntos.any(
          (a) => a.id == adjunto.id && a.tipo == adjunto.tipo,
        )) {
      throw const ErrorApi(
        'Este archivo ya no está disponible. Actualiza tus resultados.',
        estado: 404,
      );
    }
    final intento = _intento;
    try {
      final bytes = await api.archivo(
        _token!,
        adjunto,
        cuenta: _cuentaExpira != null,
      );
      if (_destruida || intento != _intento) {
        throw const ErrorApi('La consulta terminó. Vuelve a abrir tu enlace.');
      }
      _comprobarVigencia();
      return bytes;
    } on ErrorApi catch (e) {
      if (!_destruida && intento == _intento && e.accesoInvalido) {
        _invalidar(e.mensaje);
      }
      rethrow;
    }
  }

  void _comprobarVigencia() {
    if (_token == null || _paciente == null) {
      throw const ErrorApi('Abre tu enlace para consultar este archivo.');
    }
    if (!_expiracion!.isAfter(DateTime.now())) {
      final mensaje = _mensajeVencimiento;
      _invalidar(mensaje);
      throw ErrorApi(mensaje, estado: 410);
    }
  }

  String get _mensajeVencimiento => _cuentaExpira != null
      ? 'Tu sesión venció. Inicia sesión nuevamente.'
      : 'Este enlace ya venció. Pide uno nuevo a tu laboratorio.';

  void _programarVencimiento() {
    _vencimiento?.cancel();
    final espera = _expiracion!.difference(DateTime.now());
    _vencimiento = Timer(
      espera <= Duration.zero ? Duration.zero : espera,
      () => _invalidar(_mensajeVencimiento),
    );
  }

  void _invalidar(String mensaje) {
    _limpiar();
    error = mensaje;
    notifyListeners();
  }

  void cerrar() {
    final token = _cuentaExpira == null ? null : _token;
    _limpiar();
    error = null;
    notifyListeners();
    if (token != null) {
      _cerrandoCuenta = api.cerrarCuenta(token).catchError((Object _) {});
    }
  }

  void cancelarConsulta() {
    if (!activa) {
      _intento++;
      cargando = false;
    }
  }

  void _limpiar() {
    _intento++;
    if (activa) revision++;
    _vencimiento?.cancel();
    _token = null;
    _usuario = null;
    _paciente = null;
    _expiracion = null;
    _cuentaExpira = null;
    contacto = null;
    cargando = false;
    actualizando = false;
    errorActualizacion = null;
    _repositorio = EstudiosRepositorio.remoto(const []);
  }

  @override
  void dispose() {
    _destruida = true;
    _intento++;
    _vencimiento?.cancel();
    _api?.close();
    super.dispose();
  }
}
