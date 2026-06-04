import 'json_utils.dart';

class EntryTag {
  final int id;
  final String name;

  const EntryTag({required this.id, required this.name});

  factory EntryTag.fromJson(Map<String, dynamic> json) {
    return EntryTag(
      id: requireInt(json, 'id'),
      name: requireString(json, 'name'),
    );
  }
}
