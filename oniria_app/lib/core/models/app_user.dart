import 'json_utils.dart';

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

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: requireInt(json, 'id'),
      name: requireString(json, 'name'),
      email: requireString(json, 'email'),
      createdAt: readDateTime(json, 'createdAt'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }
}
