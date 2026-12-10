import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:medilinkmovil/features/estudios/data/estudio.dart';

class ErrorApi implements Exception {
  const ErrorApi(this.mensaje, {this.estado});
  final String mensaje;
  final int? estado;
  bool get accesoInvalido => [401, 403, 404, 410].contains(estado);
  @override
  String toString() => mensaje;
}

class ContactoLaboratorio {
  const ContactoLaboratorio({
    required this.nombre,
    required this.telefono,
    required this.correo,
  });
  final String nombre;
  final String telefono;
  final String correo;
}

class ResultadosPaciente {
  const ResultadosPaciente({
    required this.nombre,
    required this.expira,
    required this.estudios,
  });
  final String nombre;
  final DateTime expira;
  final List<Estudio> estudios;
}

String tokenDelEnlace(String entrada) {
  var token = entrada.trim();
  final uri = Uri.tryParse(token);
  if (uri != null && uri.hasScheme) {
    if (!['http', 'https'].contains(uri.scheme) || uri.userInfo.isNotEmpty) {
      throw const ErrorApi('Revisa que el enlace esté completo.', estado: 404);
    }
    final partes = uri.fragment.startsWith('/r/')
        ? Uri.parse(uri.fragment).pathSegments
        : uri.pathSegments;
    if (partes.length == 2 && partes.first == 'r') {
      token = partes.last;
    } else if (partes.length == 4 &&
        partes.take(3).join('/') == 'api/v1/resultados') {
      token = partes.last;
    } else {
      throw const ErrorApi('Revisa que el enlace esté completo.', estado: 404);
    }
  }
  if (!RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(token)) {
    throw const ErrorApi(
      'No encontramos este enlace. Revisa que lo hayas copiado completo.',
      estado: 404,
    );
  }
  return token;
}

class ResultadosApi {
  ResultadosApi({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();
  final Uri baseUrl;
  final http.Client _client;
  static const maxArchivo = 64 * 1024 * 1024;

  Uri _url(List<String> ruta) => baseUrl.replace(
    pathSegments: [...baseUrl.pathSegments.where((s) => s.isNotEmpty), ...ruta],
  );

  Future<http.Response> _json(
    List<String> ruta, {
    String? bearer,
    Map<String, String>? query,
    Map<String, String>? body,
    String metodo = 'GET',
    int esperado = 200,
  }) async {
    try {
      final url = _url(ruta).replace(queryParameters: query);
      final request = http.Request(metodo, url)..followRedirects = false;
      if (bearer != null) request.headers['Authorization'] = 'Bearer $bearer';
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 15));
      if (streamed.statusCode != esperado) {
        await streamed.stream.listen((_) {}).cancel();
        if (metodo == 'POST' && streamed.statusCode == 401) {
          throw const ErrorApi(
            'Usuario o contraseña incorrectos.',
            estado: 401,
          );
        }
        if (metodo == 'POST' && streamed.statusCode == 409) {
          throw const ErrorApi(
            'No se pudo crear la cuenta. Prueba con otro usuario o inicia sesión.',
            estado: 409,
          );
        }
        throw _error(streamed.statusCode);
      }
      final bytes = await _leer(streamed, 4 * 1024 * 1024);
      return http.Response.bytes(bytes, esperado);
    } on TimeoutException {
      throw const ErrorApi('La consulta tardó demasiado. Vuelve a intentar.');
    } on http.ClientException {
      throw const ErrorApi(
        'No pudimos conectar con tu laboratorio. Revisa tu conexión y vuelve a intentar.',
      );
    }
  }

  Future<ContactoLaboratorio> contacto() async {
    try {
      final data = jsonDecode(
        utf8.decode((await _json(['resultados', 'contacto'])).bodyBytes),
      ) as Map<String, dynamic>;
      return ContactoLaboratorio(
        nombre: data['nombre'] as String,
        telefono: data['telefono'] as String,
        correo: data['correo'] as String,
      );
    } on ErrorApi {
      rethrow;
    } catch (_) {
      throw const ErrorApi('No pudimos cargar el contacto del laboratorio.');
    }
  }

  Future<({String token, DateTime expira})> acceso(
    String usuario,
    String contrasena,
  ) async {
    final response = await _json(
      ['auth', 'login'],
      metodo: 'POST',
      body: {'usuario': usuario, 'contrasena': contrasena, 'tipo': 'paciente'},
    );
    final data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return (
      token: data['accessToken'] as String,
      expira: DateTime.parse(data['expira'] as String),
    );
  }

  Future<void> activar(String codigo, String usuario, String contrasena) async {
    await _json(
      ['cuentas-paciente', 'activar'],
      metodo: 'POST',
      esperado: 204,
      body: {'token': codigo, 'usuario': usuario, 'contrasena': contrasena},
    );
  }

  Future<void> cerrarCuenta(String token) async {
    await _json(
      ['auth', 'logout'],
      metodo: 'POST',
      bearer: token,
      esperado: 204,
    );
  }

  Future<void> registrarDispositivoPush(String token, String fid) async {
    await _json(
      ['cuentas-paciente', 'dispositivo-push'],
      metodo: 'PUT',
      bearer: token,
      esperado: 204,
      body: {'fid': fid},
    );
  }

  Future<ResultadosPaciente> resolver(
    String token,
    String scopeId, {
    DateTime? sesionExpira,
  }) async {
    try {
      final response = await _json(
        ['resultados', sesionExpira == null ? token : 'cuenta'],
        bearer: sesionExpira == null ? null : token,
        query: sesionExpira == null
            ? null
            : const {'incluirPendientes': 'true'},
      );
      final data =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final expira = sesionExpira ?? DateTime.parse(data['expira'] as String);
      if (!expira.isAfter(DateTime.now())) throw _error(410);
      if (data['estado'] != 'ok') throw const FormatException();
      final estudios = <Estudio>[];
      for (final orden in data['ordenes'] as List) {
        final fecha = DateTime.parse(orden['fechaEntrega'] as String).toLocal();
        final estadoOrden = orden['estado'];
        final disponible = estadoOrden == null || estadoOrden == 'cerrada';
        for (final e in orden['estudios'] as List) {
          final archivos = <Adjunto>[];
          for (final a in disponible ? e['adjuntos'] as List : const []) {
            final tipo = a['tipo'] as String;
            if (!['pdf', 'dicom'].contains(tipo)) continue;
            archivos.add(
              Adjunto(
                id: a['id'] as String,
                nombre: a['nombre'] as String,
                tipo: tipo,
                tamano: (a['tamano'] as num).toInt(),
              ),
            );
          }
          estudios.add(
            Estudio(
              id: '${orden['id']}:${e['estudioId']}',
              pacienteId: scopeId,
              folio: 'ML-${(orden['folio'] as int).toString().padLeft(5, '0')}',
              nombre: e['nombre'] as String,
              categoria: e['clave'] as String,
              lugar: '',
              fecha: '',
              medico: '',
              entrega:
                  '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}',
              estado: disponible
                  ? EstadoEstudio.lista
                  : EstadoEstudio.enProceso,
              esImagen: e['dicom'] as bool,
              origenApi: true,
              adjuntos: List.unmodifiable(archivos),
            ),
          );
        }
      }
      return ResultadosPaciente(
        nombre: data['pacienteNombre'] as String,
        expira: expira,
        estudios: List.unmodifiable(estudios),
      );
    } on ErrorApi {
      rethrow;
    } catch (_) {
      throw const ErrorApi(
        'No pudimos interpretar la información del laboratorio. Intenta nuevamente.',
      );
    }
  }

  Future<Uint8List> archivo(
    String token,
    Adjunto archivo, {
    bool cuenta = false,
  }) async {
    if (archivo.tamano > maxArchivo) {
      throw const ErrorApi(
        'Este archivo supera los 64 MiB permitidos en la app. Solicítalo al laboratorio.',
        estado: 413,
      );
    }
    try {
      final req = http.Request(
        'GET',
        _url(['resultados', cuenta ? 'cuenta' : token, 'archivos', archivo.id]),
      )..followRedirects = false;
      if (cuenta) req.headers['Authorization'] = 'Bearer $token';
      final response = await _client
          .send(req)
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        await response.stream.listen((_) {}).cancel();
        throw _error(response.statusCode);
      }
      final bytes = await _leer(response, maxArchivo);
      final correcto = archivo.tipo == 'pdf'
          ? bytes.length >= 5 &&
                ascii.decode(bytes.sublist(0, 5), allowInvalid: true) == '%PDF-'
          : bytes.length >= 132 &&
                ascii.decode(bytes.sublist(128, 132), allowInvalid: true) ==
                    'DICM';
      if (!correcto) {
        throw const ErrorApi(
          'El archivo recibido no corresponde al formato esperado. Contacta al laboratorio.',
        );
      }
      return bytes;
    } on TimeoutException {
      throw const ErrorApi('La descarga tardó demasiado. Vuelve a intentar.');
    } on http.ClientException {
      throw const ErrorApi(
        'No pudimos descargar el archivo. Revisa tu conexión.',
      );
    }
  }

  Future<Uint8List> _leer(http.StreamedResponse response, int maximo) async {
    if ((response.contentLength ?? 0) > maximo) {
      await response.stream.listen((_) {}).cancel();
      throw const ErrorApi(
        'El archivo es demasiado grande para abrirlo en la app.',
        estado: 413,
      );
    }
    final buffer = BytesBuilder(copy: false);
    await for (final parte in response.stream.timeout(
      const Duration(seconds: 45),
    )) {
      if (buffer.length + parte.length > maximo) {
        throw const ErrorApi(
          'El archivo es demasiado grande para abrirlo en la app.',
          estado: 413,
        );
      }
      buffer.add(parte);
    }
    return buffer.takeBytes();
  }

  ErrorApi _error(int estado) => ErrorApi(switch (estado) {
    410 => 'El enlace venció o fue revocado. Pide uno nuevo a tu laboratorio.',
    401 || 403 || 404 =>
      'El enlace o el archivo ya no está disponible. Contacta al laboratorio.',
    429 => 'Hay demasiadas consultas. Espera un momento y vuelve a intentar.',
    _ => 'El servicio del laboratorio no está disponible. Vuelve a intentar.',
  }, estado: estado);

  void close() => _client.close();
}
