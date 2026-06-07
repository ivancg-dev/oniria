import 'json_utils.dart';

/// Usuario autenticado que maneja el front y guarda la sesion local.
class AppUser {
  final int id;
  final String name;
  final String email;
  final DateTime? createdAt;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.createdAt,
  });

  /// Construye un usuario desde la respuesta JSON del backend.
  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: requireInt(json, 'id'),
      name: requireString(json, 'name'),
      email: requireString(json, 'email'),
      createdAt: readDateTime(json, 'createdAt'),
    );
  }

  /// Serializa el usuario para persistirlo en preferencias locales.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }
}
