import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oniria_app/core/services/api_exception.dart';
import 'package:oniria_app/core/services/api_service.dart';
import 'package:oniria_app/core/services/session_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const secureStorageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );
  String? storedToken;

  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    storedToken = null;
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, (call) async {
          return switch (call.method) {
            'read' => storedToken,
            'write' =>
              storedToken = (call.arguments as Map)['value'] as String?,
            'delete' => storedToken = null,
            _ => null,
          };
        });
  });

  tearDown(() async {
    await SessionService.logout();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, null);
  });

  test('getEntries sends pagination filters and parses the page', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/entries');
      expect(request.url.queryParameters['page'], '1');
      expect(request.url.queryParameters['size'], '10');
      expect(request.url.queryParameters['query'], 'moon');
      expect(request.url.queryParameters['title'], 'Moon');
      expect(request.url.queryParameters['text'], 'silver');
      expect(request.url.queryParameters['tag'], 'night');
      expect(request.url.queryParameters['genre'], 'Tale');
      expect(request.url.queryParameters['dateFrom'], '2026-06-01');
      expect(request.url.queryParameters['dateTo'], '2026-06-30');

      return http.Response(
        jsonEncode({
          'content': [
            {
              'id': 1,
              'title': 'Moon',
              'text': 'Dream',
              'genre': {'id': 2, 'name': 'Tale'},
              'tags': <Object>[],
            },
          ],
          'page': 1,
          'size': 10,
          'totalElements': 11,
          'totalPages': 2,
          'last': true,
        }),
        200,
      );
    });
    final api = ApiService(client: client, baseUrl: 'https://api.example/api');

    final result = await api.getEntries(
      page: 1,
      size: 10,
      query: ' moon ',
      title: 'Moon',
      text: 'silver',
      tag: 'night',
      genre: 'Tale',
      dateFrom: DateTime(2026, 6),
      dateTo: DateTime(2026, 6, 30),
    );

    expect(result.content.single.title, 'Moon');
    expect(result.totalElements, 11);
    expect(result.isLast, isTrue);
  });

  test('getEntryCalendar sends the month and parses marked days', () async {
    final api = ApiService(
      client: MockClient((request) async {
        expect(request.url.path, '/api/entries/calendar');
        expect(request.url.queryParameters['month'], '2026-06');

        return http.Response(
          jsonEncode([
            {'date': '2026-06-03', 'count': 2},
          ]),
          200,
        );
      }),
      baseUrl: 'https://api.example/api',
    );

    final days = await api.getEntryCalendar(month: DateTime(2026, 6));

    expect(days.single.date, DateTime(2026, 6, 3));
    expect(days.single.count, 2);
  });

  test('invalid entry responses become ApiException.invalidResponse', () async {
    final api = ApiService(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'content': [
              {'id': 1, 'title': 'Broken', 'text': 'Missing genre'},
            ],
            'last': true,
          }),
          200,
        ),
      ),
      baseUrl: 'https://api.example/api',
    );

    await expectLater(
      api.getEntries(),
      throwsA(
        isA<ApiException>().having(
          (exception) => exception.kind,
          'kind',
          ApiErrorKind.invalidResponse,
        ),
      ),
    );
  });

  test(
    'getEntries accepts a legacy list response and filters it locally',
    () async {
      final api = ApiService(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode([
              {
                'id': 1,
                'title': 'Moon',
                'text': 'Dream',
                'isFavorite': true,
                'genre': {'id': 2, 'name': 'Tale'},
                'tags': ['night'],
              },
              {
                'id': 2,
                'title': 'Sun',
                'text': 'Morning',
                'isFavorite': false,
                'genre': {'id': 1, 'name': 'Poetry'},
                'tags': ['day'],
              },
            ]),
            200,
          ),
        ),
        baseUrl: 'https://api.example/api',
      );

      final result = await api.getEntries(
        query: 'moon',
        genre: 'Tale',
        favorite: true,
      );

      expect(result.content.single.title, 'Moon');
      expect(result.totalElements, 1);
      expect(result.isLast, isTrue);
    },
  );

  test('media authorization is only sent to the API origin', () async {
    final api = ApiService(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'token': 'secret-token',
            'user': {'id': 1, 'name': 'Ada', 'email': 'ada@example.com'},
          }),
          200,
        ),
      ),
      baseUrl: 'https://api.example/api',
    );

    await api.login(email: 'ada@example.com', password: 'password123');

    expect(api.mediaHeadersFor('/api/images/one'), {
      'Authorization': 'Bearer secret-token',
    });
    expect(api.mediaHeadersFor('https://cdn.example/image.png'), isEmpty);
  });
}
