import 'package:flutter/foundation.dart';

class ApiConfig {
  static Uri get baseUrl {
    const configurada = String.fromEnvironment('API_BASE_URL');
    final local = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';
    final uri = Uri.parse(
      configurada.isEmpty ? 'http://$local:5080/api/v1' : configurada,
    );
    if (!uri.hasAuthority ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.userInfo.isNotEmpty) {
      throw const FormatException(
        'API_BASE_URL debe ser una URL HTTP(S) sin credenciales, consulta ni fragmento.',
      );
    }
    if (kReleaseMode && uri.scheme != 'https') {
      throw const FormatException(
        'Configura una API HTTPS para la compilación de producción.',
      );
    }
    return uri;
  }
}
