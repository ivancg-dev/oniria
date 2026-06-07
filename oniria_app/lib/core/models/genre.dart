import 'json_utils.dart';

/// Genero literario disponible para clasificar una entrada.
class Genre {
  final int id;
  final String name;

  const Genre({required this.id, required this.name});

  /// Construye un genero desde la respuesta JSON de la API.
  factory Genre.fromJson(Map<String, dynamic> json) {
    return Genre(id: requireInt(json, 'id'), name: requireString(json, 'name'));
  }
}
