/// Tipos de fallo normalizados para mostrar mensajes coherentes en la UI.
enum ApiErrorKind {
  network,
  timeout,
  unauthorized,
  validation,
  server,
  invalidResponse,
  unknown,
}

/// Excepcion propia de la capa API con categoria y codigo HTTP opcional.
class ApiException implements Exception {
  final ApiErrorKind kind;
  final String message;
  final int? statusCode;

  const ApiException(this.kind, this.message, {this.statusCode});

  bool get isUnauthorized => kind == ApiErrorKind.unauthorized;

  @override
  String toString() => message;
}
