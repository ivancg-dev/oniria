/// Borrador local de una entrada cuando el usuario sale del formulario.
class EntryDraft {
  final String title;
  final String text;
  final String tags;
  final int? genreId;

  const EntryDraft({
    required this.title,
    required this.text,
    required this.tags,
    this.genreId,
  });

  /// Recupera un borrador guardado previamente en preferencias locales.
  factory EntryDraft.fromJson(Map<String, dynamic> json) {
    final genreId = json['genreId'];

    return EntryDraft(
      title: json['title'] as String? ?? '',
      text: json['text'] as String? ?? '',
      tags: json['tags'] as String? ?? '',
      genreId: genreId is int ? genreId : null,
    );
  }

  bool get isEmpty => title.isEmpty && text.isEmpty && tags.isEmpty;

  /// Serializa el borrador para poder guardarlo fuera de memoria.
  Map<String, dynamic> toJson() {
    return {'title': title, 'text': text, 'tags': tags, 'genreId': genreId};
  }
}
