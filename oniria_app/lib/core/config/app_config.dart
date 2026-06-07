import 'package:flutter/foundation.dart';

/// Centraliza la configuracion que llega al front por `--dart-define`.
class AppConfig {
  /// URL base de la API que consume la aplicacion.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8089/api',
  );

  /// Comprueba que la URL configurada sea valida antes de arrancar la app.
  static String? validate() {
    final uri = Uri.tryParse(apiBaseUrl);

    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return 'API_BASE_URL is not a valid URL.';
    }

    if (kReleaseMode && uri.scheme != 'https') {
      return 'API_BASE_URL must use HTTPS in release builds.';
    }

    return null;
  }
}
