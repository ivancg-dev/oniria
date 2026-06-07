import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config/app_config.dart';
import '../models/app_user.dart';
import '../models/calendar_day_count.dart';
import '../models/entry.dart';
import '../models/entry_filters.dart';
import '../models/entry_statistics.dart';
import '../models/genre.dart';
import '../models/json_utils.dart';
import '../models/paged_result.dart';
import 'api_exception.dart';
import 'session_service.dart';

/// Cliente centralizado de la API REST de Oniria.
///
/// Todas las pantallas pasan por este servicio para autenticacion, entradas,
/// imagenes, calendario y estadisticas. Tambien normaliza errores de red y
/// respuestas invalidas en [ApiException].
class ApiService {
  ApiService({
    http.Client? client,
    String? baseUrl,
    Duration requestTimeout = const Duration(seconds: 15),
    Duration uploadTimeout = const Duration(seconds: 60),
  }) : this._internal(
         client: client,
         baseUrl: baseUrl,
         requestTimeout: requestTimeout,
         uploadTimeout: uploadTimeout,
       );

  ApiService._internal({
    http.Client? client,
    String? baseUrl,
    required this._requestTimeout,
    required this._uploadTimeout,
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? AppConfig.apiBaseUrl;

  static final instance = ApiService();

  final http.Client _client;
  final String _baseUrl;
  final Duration _requestTimeout;
  final Duration _uploadTimeout;

  /// Valida la configuracion antes de crear la aplicacion.
  static String? validateConfiguration() => AppConfig.validate();

  /// Registra un usuario nuevo y devuelve sus datos publicos.
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _request(
      () async => _client.post(
        _uri('/auth/register'),
        headers: await _headers(authenticated: false),
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      ),
    );

    return _parse(() => AppUser.fromJson(_decodeObject(response.body, 'user')));
  }

  /// Autentica al usuario, guarda el token y devuelve el perfil.
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final response = await _request(
      () async => _client.post(
        _uri('/auth/login'),
        headers: await _headers(authenticated: false),
        body: jsonEncode({'email': email, 'password': password}),
      ),
    );
    return _guard(() async {
      final data = _decodeObject(response.body, 'authentication response');
      final token = data['token'];

      if (token is! String || token.isEmpty) {
        throw const ApiException(
          ApiErrorKind.invalidResponse,
          'The server returned an invalid authentication token.',
        );
      }

      final user = AppUser.fromJson(expectJsonObject(data['user'], 'user'));
      await SessionService.saveSession(token: token, user: user);
      return user;
    });
  }

  /// Obtiene el usuario asociado al token guardado.
  Future<AppUser> getCurrentUser() async {
    final response = await _request(
      () async => _client.get(_uri('/auth/me'), headers: await _headers()),
    );
    return _guard(() async {
      final user = AppUser.fromJson(_decodeObject(response.body, 'user'));
      await SessionService.saveUser(user);
      return user;
    });
  }

  /// Cierra la sesion remota cuando es posible y siempre limpia la local.
  Future<void> logout() async {
    try {
      await _request(
        () async =>
            _client.post(_uri('/auth/logout'), headers: await _headers()),
      );
    } on ApiException {
      // Local logout must always succeed, even when the API is unavailable.
    } finally {
      await SessionService.logout();
    }
  }

  /// Carga los generos literarios disponibles para clasificar entradas.
  Future<List<Genre>> getGenres() async {
    final response = await _request(
      () async => _client.get(_uri('/genres'), headers: await _headers()),
    );

    return _parse(
      () => _decodeList(response.body, 'genres')
          .map((genre) => Genre.fromJson(expectJsonObject(genre, 'genre')))
          .toList(growable: false),
    );
  }

  /// Crea una entrada nueva en el backend.
  Future<Entry> createEntry({
    required String title,
    required String text,
    required int genreId,
    required List<String> tags,
    String? imageUrl,
  }) async {
    final response = await _request(
      () async => _client.post(
        _uri('/entries'),
        headers: await _headers(),
        body: jsonEncode({
          'title': title,
          'text': text,
          'imageUrl': imageUrl,
          'songUrl': null,
          'genreId': genreId,
          'tags': tags,
        }),
      ),
    );

    return _parse(() => Entry.fromJson(_decodeObject(response.body, 'entry')));
  }

  /// Actualiza una entrada existente del usuario autenticado.
  Future<Entry> updateEntry({
    required int entryId,
    required String title,
    required String text,
    required int genreId,
    required List<String> tags,
    String? imageUrl,
  }) async {
    final response = await _request(
      () async => _client.put(
        _uri('/entries/$entryId'),
        headers: await _headers(),
        body: jsonEncode({
          'title': title,
          'text': text,
          'imageUrl': imageUrl,
          'songUrl': null,
          'genreId': genreId,
          'tags': tags,
        }),
      ),
    );

    return _parse(() => Entry.fromJson(_decodeObject(response.body, 'entry')));
  }

  /// Borra una entrada del usuario autenticado.
  Future<void> deleteEntry(int entryId) async {
    await _request(
      () async =>
          _client.delete(_uri('/entries/$entryId'), headers: await _headers()),
    );
  }

  /// Alterna el estado de favorito y devuelve la entrada actualizada.
  Future<Entry> toggleFavorite(int entryId) async {
    final response = await _request(
      () async => _client.put(
        _uri('/entries/$entryId/favorite'),
        headers: await _headers(),
      ),
    );

    return _parse(() => Entry.fromJson(_decodeObject(response.body, 'entry')));
  }

  /// Carga una pagina de entradas aplicando filtros opcionales.
  Future<PagedResult<Entry>> getEntries({
    int page = 0,
    int size = 20,
    String? query,
    String? title,
    String? text,
    String? tag,
    String? genre,
    bool? favorite,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) async {
    final response = await _request(
      () async => _client.get(
        _uri('/entries', {
          'page': '$page',
          'size': '$size',
          if (query != null && query.trim().isNotEmpty) 'query': query.trim(),
          if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
          if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
          if (tag != null && tag.trim().isNotEmpty) 'tag': tag.trim(),
          if (genre != null && genre.trim().isNotEmpty) 'genre': genre.trim(),
          if (favorite != null) 'favorite': '$favorite',
          if (dateFrom != null) 'dateFrom': _formatDate(dateFrom),
          if (dateTo != null) 'dateTo': _formatDate(dateTo),
        }),
        headers: await _headers(),
      ),
    );

    return _parse(() {
      final data = jsonDecode(response.body);

      if (data is List) {
        return _legacyEntriesPage(
          data,
          page: page,
          size: size,
          query: query,
          title: title,
          text: text,
          tag: tag,
          genre: genre,
          favorite: favorite,
          dateFrom: dateFrom,
          dateTo: dateTo,
        );
      }

      final pageJson = expectJsonObject(data, 'entries page');
      final content = expectJsonList(pageJson['content'], 'entries content')
          .map((entry) => Entry.fromJson(expectJsonObject(entry, 'entry')))
          .toList(growable: false);

      return PagedResult<Entry>(
        content: content,
        page: readInt(pageJson, 'page', fallback: page),
        size: readInt(pageJson, 'size', fallback: size),
        totalElements: readInt(
          pageJson,
          'totalElements',
          fallback: content.length,
        ),
        totalPages: readInt(pageJson, 'totalPages', fallback: 1),
        isLast: readBool(pageJson, 'last', fallback: true),
      );
    });
  }

  PagedResult<Entry> _legacyEntriesPage(
    List<dynamic> data, {
    required int page,
    required int size,
    String? query,
    String? title,
    String? text,
    String? tag,
    String? genre,
    bool? favorite,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) {
    final entries = data
        .map((entry) => Entry.fromJson(expectJsonObject(entry, 'entry')))
        .where((entry) {
          final normalizedQuery = query?.trim().toLowerCase() ?? '';
          final normalizedTitle = title?.trim().toLowerCase() ?? '';
          final normalizedText = text?.trim().toLowerCase() ?? '';
          final normalizedTag = tag?.trim().toLowerCase() ?? '';
          final matchesQuery =
              normalizedQuery.isEmpty ||
              entry.title.toLowerCase().contains(normalizedQuery) ||
              entry.text.toLowerCase().contains(normalizedQuery);
          final matchesTitle =
              normalizedTitle.isEmpty ||
              entry.title.toLowerCase().contains(normalizedTitle);
          final matchesText =
              normalizedText.isEmpty ||
              entry.text.toLowerCase().contains(normalizedText);
          final matchesTag =
              normalizedTag.isEmpty ||
              entry.tags.any(
                (entryTag) =>
                    entryTag.name.toLowerCase().contains(normalizedTag),
              );
          final matchesGenre =
              genre == null ||
              genre.trim().isEmpty ||
              entry.genre.name == genre.trim();
          final matchesFavorite =
              favorite == null || entry.isFavorite == favorite;
          final matchesDate = _matchesDateRange(
            entry.createdAt,
            dateFrom,
            dateTo,
          );

          return matchesQuery &&
              matchesTitle &&
              matchesText &&
              matchesTag &&
              matchesGenre &&
              matchesFavorite &&
              matchesDate;
        })
        .toList(growable: false);
    final safeSize = size < 1 ? 20 : size;
    final safePage = page < 0 ? 0 : page;
    final start = safePage * safeSize;
    final end = (start + safeSize).clamp(0, entries.length);
    final content = start >= entries.length
        ? <Entry>[]
        : entries.sublist(start, end);
    final totalPages = entries.isEmpty
        ? 0
        : ((entries.length - 1) ~/ safeSize) + 1;

    return PagedResult<Entry>(
      content: content,
      page: safePage,
      size: safeSize,
      totalElements: entries.length,
      totalPages: totalPages,
      isLast: safePage >= totalPages - 1,
    );
  }

  /// Recupera todas las paginas de entradas que cumplen los filtros.
  Future<List<Entry>> getAllEntries({
    EntryFilters filters = const EntryFilters(),
  }) async {
    final normalizedFilters = filters.normalized();
    final entries = <Entry>[];
    var page = 0;

    while (true) {
      final result = await getEntries(
        page: page,
        size: 100,
        query: normalizedFilters.query,
        title: normalizedFilters.title,
        text: normalizedFilters.text,
        tag: normalizedFilters.tag,
        genre: normalizedFilters.genre,
        favorite: normalizedFilters.favoritesOnly ? true : null,
        dateFrom: normalizedFilters.dateFrom,
        dateTo: normalizedFilters.dateTo,
      );

      entries.addAll(result.content);
      if (result.isLast || result.content.isEmpty) {
        return entries;
      }

      page++;
    }
  }

  /// Obtiene estadisticas agregadas del diario.
  Future<EntryStatistics> getStats({
    DateTime? dateFrom,
    DateTime? dateTo,
  }) async {
    final response = await _request(
      () async => _client.get(
        _uri('/entries/stats', {
          if (dateFrom != null) 'dateFrom': _formatDate(dateFrom),
          if (dateTo != null) 'dateTo': _formatDate(dateTo),
        }),
        headers: await _headers(),
      ),
    );

    return _parse(
      () =>
          EntryStatistics.fromJson(_decodeObject(response.body, 'statistics')),
    );
  }

  /// Devuelve el numero de entradas por dia para el mes indicado.
  Future<List<CalendarDayCount>> getEntryCalendar({
    required DateTime month,
  }) async {
    final response = await _request(
      () async => _client.get(
        _uri('/entries/calendar', {'month': _formatMonth(month)}),
        headers: await _headers(),
      ),
    );

    return _parse(
      () => _decodeList(response.body, 'calendar')
          .map(
            (day) => CalendarDayCount.fromJson(
              expectJsonObject(day, 'calendar day'),
            ),
          )
          .toList(growable: false),
    );
  }

  /// Sube una imagen y devuelve la URL relativa que referencia el backend.
  Future<String> uploadImage(XFile image) async {
    final length = await image.length();
    if (length > 10 * 1024 * 1024) {
      throw const ApiException(
        ApiErrorKind.validation,
        'The selected image is larger than 10 MB.',
      );
    }

    return _guard(() async {
      final request = http.MultipartRequest('POST', _uri('/images'));
      request.headers.addAll(await _headers(includeContentType: false));
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          await image.readAsBytes(),
          filename: image.name,
        ),
      );

      final streamedResponse = await _client
          .send(request)
          .timeout(_uploadTimeout);
      final response = await http.Response.fromStream(streamedResponse);
      await _ensureSuccess(response);
      final data = _decodeObject(response.body, 'image upload');
      final imageUrl = data['imageUrl'];

      if (imageUrl is! String || imageUrl.isEmpty) {
        throw const ApiException(
          ApiErrorKind.invalidResponse,
          'The server returned an invalid image URL.',
        );
      }

      return imageUrl;
    });
  }

  /// Elimina una imagen subida si pertenece al endpoint gestionado por la API.
  Future<void> deleteImage(String? imageUrl) async {
    if (imageUrl == null || !imageUrl.startsWith('/api/images/')) {
      return;
    }

    await _request(
      () async => _client.delete(
        Uri.parse(resolveMediaUrl(imageUrl)),
        headers: await _headers(),
      ),
    );
  }

  /// Convierte rutas relativas de media en URLs absolutas.
  String resolveMediaUrl(String path) {
    final uri = Uri.tryParse(path);

    if (uri != null && uri.hasScheme) {
      return path;
    }

    final apiUri = Uri.parse(_baseUrl);
    final origin = apiUri.replace(path: '', query: null, fragment: null);
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final normalizedOrigin = origin.toString().replaceFirst(RegExp(r'/$'), '');

    return '$normalizedOrigin$normalizedPath';
  }

  /// Devuelve cabeceras de autenticacion para cargar media protegida.
  Map<String, String> mediaHeadersFor(String path) {
    final token = SessionService.cachedToken;
    final mediaUri = Uri.tryParse(resolveMediaUrl(path));
    final apiUri = Uri.tryParse(_baseUrl);

    if (token == null ||
        mediaUri == null ||
        apiUri == null ||
        !_hasSameOrigin(mediaUri, apiUri)) {
      return const {};
    }

    return {'Authorization': 'Bearer $token'};
  }

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final base = Uri.parse(_baseUrl);
    final basePath = base.path.replaceFirst(RegExp(r'/$'), '');
    final normalizedPath = path.startsWith('/') ? path : '/$path';

    return base.replace(
      path: '$basePath$normalizedPath',
      queryParameters: queryParameters,
    );
  }

  bool _matchesDateRange(
    DateTime? value,
    DateTime? dateFrom,
    DateTime? dateTo,
  ) {
    if (dateFrom == null && dateTo == null) {
      return true;
    }

    if (value == null) {
      return false;
    }

    final date = DateTime(value.year, value.month, value.day);
    final from = dateFrom == null
        ? null
        : DateTime(dateFrom.year, dateFrom.month, dateFrom.day);
    final to = dateTo == null
        ? null
        : DateTime(dateTo.year, dateTo.month, dateTo.day);

    return (from == null || !date.isBefore(from)) &&
        (to == null || !date.isAfter(to));
  }

  String _formatMonth(DateTime value) {
    return '${value.year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime value) {
    return '${value.year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}-'
        '${value.day.toString().padLeft(2, '0')}';
  }

  Future<http.Response> _request(
    Future<http.Response> Function() request,
  ) async {
    return _guard(() async {
      final response = await request().timeout(_requestTimeout);
      await _ensureSuccess(response);
      return response;
    });
  }

  Future<T> _guard<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        ApiErrorKind.timeout,
        'The request took too long. Please try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        ApiErrorKind.network,
        'The server could not be reached. Check your connection.',
      );
    } on FormatException {
      throw const ApiException(
        ApiErrorKind.invalidResponse,
        'The server returned an invalid response.',
      );
    } catch (_) {
      throw const ApiException(
        ApiErrorKind.unknown,
        'An unexpected error occurred.',
      );
    }
  }

  Future<void> _ensureSuccess(http.Response response) async {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    final message = _readErrorMessage(response.body);

    if (response.statusCode == 401 || response.statusCode == 403) {
      await SessionService.logout();
      throw ApiException(
        ApiErrorKind.unauthorized,
        message ?? 'Your session has expired.',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode >= 400 && response.statusCode < 500) {
      throw ApiException(
        ApiErrorKind.validation,
        message ?? 'The request could not be completed.',
        statusCode: response.statusCode,
      );
    }

    throw ApiException(
      ApiErrorKind.server,
      message ?? 'The server returned an error.',
      statusCode: response.statusCode,
    );
  }

  Map<String, dynamic> _decodeObject(String body, String context) {
    return expectJsonObject(jsonDecode(body), context);
  }

  List<dynamic> _decodeList(String body, String context) {
    return expectJsonList(jsonDecode(body), context);
  }

  T _parse<T>(T Function() parser) {
    try {
      return parser();
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException(
        ApiErrorKind.invalidResponse,
        'The server returned an invalid response.',
      );
    } on TypeError {
      throw const ApiException(
        ApiErrorKind.invalidResponse,
        'The server returned an invalid response.',
      );
    }
  }

  String? _readErrorMessage(String body) {
    if (body.isEmpty) {
      return null;
    }

    try {
      final data = expectJsonObject(jsonDecode(body), 'error');
      return data['message'] as String?;
    } on Object {
      return null;
    }
  }

  Future<Map<String, String>> _headers({
    bool authenticated = true,
    bool includeContentType = true,
  }) async {
    final headers = <String, String>{};

    if (includeContentType) {
      headers['Content-Type'] = 'application/json';
    }

    if (authenticated) {
      final token = await SessionService.getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  bool _hasSameOrigin(Uri first, Uri second) {
    return first.scheme == second.scheme &&
        first.host == second.host &&
        first.port == second.port;
  }
}
