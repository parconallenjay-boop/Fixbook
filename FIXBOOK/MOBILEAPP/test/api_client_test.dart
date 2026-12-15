import 'dart:convert';

import 'package:fixbook_mobile/core/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _MemoryStore implements KeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

void main() {
  test('sends bearer token and unwraps the API response envelope', () async {
    late http.Request captured;
    final client = ApiClient(
      defaultBaseUrl: 'https://fixbook.example/FIXBOOK/api/v1',
      storage: _MemoryStore(),
      httpClient: MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {'id': 1, 'name': 'Plumbing'},
            ],
            'message': 'OK',
            'errors': {},
          }),
          200,
        );
      }),
    );
    await client.initialize();
    await client.saveToken('test-token');

    final data = await client.get('/services');

    expect(captured.method, 'GET');
    expect(captured.url.path, '/FIXBOOK/api/v1/services');
    expect(captured.headers['Authorization'], 'Bearer test-token');
    expect(data, [
      {'id': 1, 'name': 'Plumbing'},
    ]);
    client.close();
  });

  test('preserves API validation errors for the UI', () async {
    final client = ApiClient(
      defaultBaseUrl: 'https://fixbook.example/api/v1',
      storage: _MemoryStore(),
      httpClient: MockClient((_) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'data': null,
            'message': 'Please correct the highlighted fields.',
            'errors': {
              'email': ['Enter a valid email address.'],
            },
          }),
          422,
        );
      }),
    );
    await client.initialize();

    await expectLater(
      client.post(
        '/auth/login',
        authenticated: false,
        body: {'email': 'bad', 'password': 'secret'},
      ),
      throwsA(
        isA<ApiException>()
            .having((error) => error.statusCode, 'status code', 422)
            .having((error) => error.errors['email'], 'email errors', [
              'Enter a valid email address.',
            ]),
      ),
    );
    client.close();
  });

  test('normalizes server roots and drops token on server change', () async {
    final store = _MemoryStore();
    final client = ApiClient(
      defaultBaseUrl: 'http://10.0.2.2/FIXBOOK/api/v1',
      storage: store,
      httpClient: MockClient((_) async => http.Response('{}', 200)),
    );
    await client.initialize();
    await client.saveToken('old-server-token');

    await client.setBaseUrl('http://192.168.1.12/FIXBOOK/');

    expect(client.baseUrl, 'http://192.168.1.12/FIXBOOK/api/v1');
    expect(client.accessToken, isNull);
    expect(store.values['fixbook_api_base_url'], client.baseUrl);
    expect(store.values.containsKey('fixbook_access_token'), isFalse);
    client.close();
  });

  test(
    'uses the laptop IP and migrates a saved emulator localhost URL',
    () async {
      final store = _MemoryStore()
        ..values['fixbook_api_base_url'] = 'http://10.0.2.2/FIXBOOK/api/v1';
      final client = ApiClient(
        defaultBaseUrl: 'http://192.168.1.59/FIXBOOK/api/v1',
        storage: store,
        httpClient: MockClient((_) async => http.Response('{}', 200)),
      );

      await client.initialize();

      expect(client.baseUrl, 'http://192.168.1.59/FIXBOOK/api/v1');
      expect(store.values['fixbook_api_base_url'], client.baseUrl);
      client.close();
    },
  );

  test('clears an expired bearer token and notifies the session', () async {
    final store = _MemoryStore();
    var sessionExpired = false;
    final client = ApiClient(
      defaultBaseUrl: 'https://fixbook.example/api/v1',
      storage: store,
      httpClient: MockClient((_) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'data': null,
            'message': 'Authentication required.',
            'errors': {},
          }),
          401,
        );
      }),
    );
    await client.initialize();
    await client.saveToken('expired-token');
    client.onUnauthorized = () => sessionExpired = true;

    await expectLater(client.get('/profile'), throwsA(isA<ApiException>()));

    expect(sessionExpired, isTrue);
    expect(client.accessToken, isNull);
    expect(store.values.containsKey('fixbook_access_token'), isFalse);
    client.close();
  });
}
