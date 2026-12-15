import 'dart:convert';

import 'package:fixbook_mobile/app.dart';
import 'package:fixbook_mobile/core/api_client.dart';
import 'package:fixbook_mobile/core/session_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _MemoryStore implements KeyValueStore {
  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}

  @override
  Future<void> delete(String key) async {}
}

void main() {
  testWidgets('shows the web-style service catalog before sign-in', (
    tester,
  ) async {
    final client = ApiClient(
      defaultBaseUrl: 'https://fixbook.example/api/v1',
      storage: _MemoryStore(),
      httpClient: MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': request.url.path.endsWith('/services')
                ? [
                    {'id': 1, 'name': 'Plumbing'},
                  ]
                : <dynamic>[],
            'message': 'OK',
            'errors': {},
          }),
          200,
        );
      }),
    );
    final session = SessionController(client);
    await session.initialize();

    await tester.pumpWidget(FixBookApp(session: session));
    await tester.pumpAndSettle();

    expect(find.text('FixBook'), findsOneWidget);
    expect(find.text('Explore services  →'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Welcome back'), findsNothing);
    client.close();
  });
}
