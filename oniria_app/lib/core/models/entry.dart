import 'entry_tag.dart';
import 'genre.dart';
import 'json_utils.dart';

/// Entrada del diario que se muestra y edita en la aplicacion.
class Entry {
  final int id;
  final String title;
  final String text;
  final String? imageUrl;
  final String? songUrl;
  final bool isFavorite;
  final int wordCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Genre genre;
  final List<EntryTag> tags;

  const Entry({
    required this.id,
    required this.title,
    required this.text,
    required this.genre,
    required this.tags,
    this.imageUrl,
    this.songUrl,
    this.isFavorite = false,
    this.wordCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  /// Adapta la respuesta JSON de la API al modelo usado por Flutter.
  factory Entry.fromJson(Map<String, dynamic> json) {
    final genreJson = expectJsonObject(json['genre'], 'genre');
    final tagList = expectJsonList(json['tags'] ?? const <dynamic>[], 'tags');

    return Entry(
      id: requireInt(json, 'id'),
      title: requireString(json, 'title'),
      text: requireString(json, 'text'),
      imageUrl: json['imageUrl'] as String?,
      songUrl: json['songUrl'] as String?,
      isFavorite: readBool(json, 'isFavorite'),
      wordCount: readInt(json, 'wordCount'),
      createdAt: readDateTime(json, 'createdAt'),
      updatedAt: readDateTime(json, 'updatedAt'),
      genre: Genre.fromJson(genreJson),
      tags: tagList.map(_tagFromJson).toList(growable: false),
    );
  }

  static EntryTag _tagFromJson(Object? value) {
    if (value is String) {
      return EntryTag(id: 0, name: value);
    }

    return EntryTag.fromJson(expectJsonObject(value, 'tag'));
  }

  /// Crea una copia modificada sin perder los campos que no cambian.
  Entry copyWith({
    String? title,
    String? text,
    String? imageUrl,
    bool clearImage = false,
    bool? isFavorite,
    int? wordCount,
    Genre? genre,
    List<EntryTag>? tags,
  }) {
    return Entry(
      id: id,
      title: title ?? this.title,
      text: text ?? this.text,
      imageUrl: clearImage ? null : imageUrl ?? this.imageUrl,
      songUrl: songUrl,
      isFavorite: isFavorite ?? this.isFavorite,
      wordCount: wordCount ?? this.wordCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
      genre: genre ?? this.genre,
      tags: tags ?? this.tags,
    );
  }
}
