import 'json_utils.dart';

class Genre {
  final int id;
  final String name;

  const Genre({required this.id, required this.name});

  factory Genre.fromJson(Map<String, dynamic> json) {
    return Genre(id: requireInt(json, 'id'), name: requireString(json, 'name'));
  }
}
