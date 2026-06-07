import 'dart:convert';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/entry.dart';

/// Formatos soportados para exportar entradas fuera de la aplicacion.
enum ExportFormat { txt, json, pdf }

/// Genera archivos descargables con las entradas seleccionadas.
class ExportService {
  const ExportService();

  /// Exporta entradas como texto, JSON o PDF y devuelve la ruta/URI generada.
  Future<String?> exportEntries({
    required List<Entry> entries,
    required ExportFormat format,
    String basename = 'oniria-entries',
  }) async {
    if (entries.isEmpty) {
      return null;
    }

    final safeBasename = basename.replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '-');
    final bytes = switch (format) {
      ExportFormat.txt => Uint8List.fromList(utf8.encode(_toText(entries))),
      ExportFormat.json => Uint8List.fromList(
        utf8.encode(
          const JsonEncoder.withIndent('  ').convert(_toJson(entries)),
        ),
      ),
      ExportFormat.pdf => await _toPdf(entries),
    };

    return FileSaver.instance.saveFile(
      name: safeBasename,
      bytes: bytes,
      fileExtension: format.name,
      mimeType: switch (format) {
        ExportFormat.txt => MimeType.text,
        ExportFormat.json => MimeType.json,
        ExportFormat.pdf => MimeType.pdf,
      },
    );
  }

  String _toText(List<Entry> entries) {
    final buffer = StringBuffer()
      ..writeln('Oniria - export')
      ..writeln('Entries: ${entries.length}')
      ..writeln();

    for (final entry in entries) {
      buffer
        ..writeln('== ${entry.title} ==')
        ..writeln('Date: ${_formatDateTime(entry.createdAt)}')
        ..writeln('Genre: ${entry.genre.name}')
        ..writeln('Favorite: ${entry.isFavorite ? 'yes' : 'no'}')
        ..writeln('Tags: ${entry.tags.map((tag) => tag.name).join(', ')}')
        ..writeln('Words: ${entry.wordCount}')
        ..writeln()
        ..writeln(entry.text)
        ..writeln()
        ..writeln('---')
        ..writeln();
    }

    return buffer.toString();
  }

  List<Map<String, dynamic>> _toJson(List<Entry> entries) {
    return entries
        .map(
          (entry) => {
            'id': entry.id,
            'title': entry.title,
            'text': entry.text,
            'imageUrl': entry.imageUrl,
            'songUrl': entry.songUrl,
            'favorite': entry.isFavorite,
            'wordCount': entry.wordCount,
            'createdAt': entry.createdAt?.toIso8601String(),
            'updatedAt': entry.updatedAt?.toIso8601String(),
            'genre': {'id': entry.genre.id, 'name': entry.genre.name},
            'tags': entry.tags
                .map((tag) => {'id': tag.id, 'name': tag.name})
                .toList(growable: false),
          },
        )
        .toList(growable: false);
  }

  Future<Uint8List> _toPdf(List<Entry> entries) async {
    final document = pw.Document();

    document.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          margin: const pw.EdgeInsets.all(32),
          theme: pw.ThemeData.withFont(),
        ),
        header: (_) => pw.Text(
          'Oniria',
          style: pw.TextStyle(
            color: PdfColors.amber800,
            fontSize: 20,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        build: (_) => [
          pw.Text(
            'Exported entries',
            style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text('${entries.length} entries'),
          pw.SizedBox(height: 24),
          ...entries.expand(
            (entry) => [
              pw.Container(
                padding: const pw.EdgeInsets.only(bottom: 6),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(color: PdfColors.grey300),
                  ),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      entry.title,
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      [
                        _formatDateTime(entry.createdAt),
                        entry.genre.name,
                        if (entry.tags.isNotEmpty)
                          entry.tags.map((tag) => tag.name).join(', '),
                      ].join('  |  '),
                      style: const pw.TextStyle(
                        color: PdfColors.grey700,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                entry.text,
                style: const pw.TextStyle(fontSize: 12, lineSpacing: 4),
              ),
              pw.SizedBox(height: 24),
            ],
          ),
        ],
      ),
    );

    return document.save();
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) {
      return 'No date';
    }

    final local = dateTime.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }
}
