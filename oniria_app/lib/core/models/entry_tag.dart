import 'json_utils.dart';

/// Etiqueta asociada a una entrada para facilitar busqueda y agrupacion.
class EntryTag {
  final int id;
  final String name;

  const EntryTag({required this.id, required this.name});

  /// Construye una etiqueta desde la respuesta JSON de la API.
  factory EntryTag.fromJson(Map<String, dynamic> json) {
    return EntryTag(
      id: requireInt(json, 'id'),
      name: requireString(json, 'name'),
    );
  }
}
