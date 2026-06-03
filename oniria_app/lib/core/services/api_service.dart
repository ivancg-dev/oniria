import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8089/api';

  static Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    return response.statusCode == 200;
  }

  static Future<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return null;
  }

  static Future<bool> createEntry({
    required String title,
    required String text,
    required int userId,
    required int genreId,
    required List<String> tags, String? imageUrl,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/entries'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'title': title,
        'text': text,
        'imageUrl': imageUrl,
        'songUrl': null,
        'userId': userId,
        'genreId': genreId,
        'tags': tags,
      }),
    );

    return response.statusCode == 200;
  }

  static Future<List<dynamic>> getEntriesByUser(int userId) async {
    final url = '$baseUrl/entries/user/$userId';

    print('GET $url');

    final response = await http.get(
      Uri.parse(url),
    );

    print('STATUS: ${response.statusCode}');
    print('BODY: ${response.body}');

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return [];
  }

  static Future<List<dynamic>> getRecentEntries(int userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/entries/user/$userId'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return [];
  }

  static Future<bool> deleteEntry(int entryId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/entries/$entryId'),
    );

    return response.statusCode == 200;
  }

  static Future<bool> updateEntry({
    required int entryId,
    required String title,
    required String text,
    required int genreId,
    required List<String> tags, String? imageUrl,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/entries/$entryId'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'title': title,
        'text': text,
        'imageUrl': imageUrl,
        'songUrl': null,
        'genreId': genreId,
        'tags': tags,
      }),
    );

    return response.statusCode == 200;
  }

  static Future<Map<String, dynamic>?> getStats(int userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/entries/stats/$userId'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return null;
  }

  static Future<Map<String, dynamic>?> getHomeStats(
      int userId,
      ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/entries/stats/$userId'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return null;
  }

  static Future<Map<String, dynamic>?> toggleFavorite(int entryId) async {
    final response = await http.put(
      Uri.parse('$baseUrl/entries/$entryId/favorite'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return null;
  }

  static Future<List<dynamic>> searchEntries({
    required int userId,
    String? query,
    String? tag,
  }) async {
    final uri = Uri.parse('$baseUrl/entries/search').replace(
      queryParameters: {
        'userId': userId.toString(),
        if (query != null && query.isNotEmpty) 'query': query,
        if (tag != null && tag.isNotEmpty) 'tag': tag,
      },
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return [];
  }

  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userEmail');
  }

  static Future<String?> uploadImage(String imagePath) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/upload/image'),
    );

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        imagePath,
      ),
    );

    final response = await request.send();

    if (response.statusCode == 200) {
      final body = await response.stream.bytesToString();
      final data = jsonDecode(body);

      return data['imageUrl'];
    }

    return null;
  }

}