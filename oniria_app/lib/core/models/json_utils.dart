/// Exige que un valor JSON sea un objeto y devuelve un mapa tipado.
Map<String, dynamic> expectJsonObject(Object? value, String context) {
  if (value is Map<String, dynamic>) {
    return value;
  }

  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }

  throw FormatException('$context must be a JSON object.');
}

/// Exige que un valor JSON sea una lista.
List<dynamic> expectJsonList(Object? value, String context) {
  if (value is List<dynamic>) {
    return value;
  }

  throw FormatException('$context must be a JSON array.');
}

/// Lee una cadena obligatoria o lanza un error de formato.
String requireString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) {
    return value;
  }

  throw FormatException('$key must be a string.');
}

/// Lee un entero obligatorio, aceptando numeros JSON equivalentes.
int requireInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  throw FormatException('$key must be an integer.');
}

/// Lee un entero opcional con valor por defecto.
int readInt(Map<String, dynamic> json, String key, {int fallback = 0}) {
  final value = json[key];
  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  return fallback;
}

/// Lee un booleano opcional con valor por defecto.
bool readBool(Map<String, dynamic> json, String key, {bool fallback = false}) {
  final value = json[key];
  return value is bool ? value : fallback;
}

/// Lee una fecha ISO opcional devolviendo null si no es valida.
DateTime? readDateTime(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    return null;
  }

  return DateTime.tryParse(value);
}
