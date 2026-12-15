import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

abstract interface class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class SecureKeyValueStore implements KeyValueStore {
  SecureKeyValueStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.errors = const {}});

  final String message;
  final int? statusCode;
  final Map<String, dynamic> errors;

  @override
  String toString() => message;
}

class ApiClient {
  static const defaultBaseUrl = 'http://192.168.1.59/FIXBOOK/api/v1';
  static const _environmentBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: defaultBaseUrl,
  );

  ApiClient({
    http.Client? httpClient,
    KeyValueStore? storage,
    String? defaultBaseUrl,
  }) : _http = httpClient ?? http.Client(),
       _storage = storage ?? SecureKeyValueStore(),
       _defaultBaseUrl = defaultBaseUrl ?? _environmentBaseUrl,
       _baseUrl = defaultBaseUrl ?? _environmentBaseUrl;

  static const _tokenKey = 'fixbook_access_token';
  static const _baseUrlKey = 'fixbook_api_base_url';
  static const _defaultBaseUrlKey = 'fixbook_default_api_base_url';
  static const _timeout = Duration(seconds: 25);

  final http.Client _http;
  final KeyValueStore _storage;
  final String _defaultBaseUrl;
  String _baseUrl;
  String? _accessToken;

  String get baseUrl => _baseUrl;
  String? get accessToken => _accessToken;
  void Function()? onUnauthorized;

  Future<void> initialize() async {
    final storedBaseUrl = await _storage.read(_baseUrlKey);
    final previousDefault = await _storage.read(_defaultBaseUrlKey);
    if (storedBaseUrl == null) {
      await _storage.write(_baseUrlKey, _baseUrl);
    } else if (storedBaseUrl == previousDefault ||
        _isLoopback(Uri.tryParse(storedBaseUrl)?.host)) {
      _baseUrl = _defaultBaseUrl;
      await _storage.write(_baseUrlKey, _baseUrl);
    } else {
      _baseUrl = storedBaseUrl;
    }
    await _storage.write(_defaultBaseUrlKey, _defaultBaseUrl);
    _accessToken = await _storage.read(_tokenKey);
  }

  Future<void> setBaseUrl(String value) async {
    final parsed = Uri.tryParse(value.trim());
    if (parsed == null ||
        !{'http', 'https'}.contains(parsed.scheme) ||
        parsed.host.isEmpty ||
        parsed.userInfo.isNotEmpty ||
        parsed.hasQuery ||
        parsed.hasFragment) {
      throw const ApiException(
        'Enter a valid server address, such as http://192.168.1.20/FIXBOOK.',
      );
    }

    var path = parsed.path.replaceAll(RegExp(r'/+$'), '');
    if (!path.endsWith('/api/v1')) {
      path = '$path/api/v1';
    }
    _baseUrl = parsed.replace(path: path).toString();
    await _storage.write(_baseUrlKey, _baseUrl);
    await _storage.write(_defaultBaseUrlKey, _defaultBaseUrl);
    await clearToken();
  }

  Future<void> saveToken(String token) async {
    _accessToken = token;
    await _storage.write(_tokenKey, token);
  }

  Future<void> clearToken() async {
    _accessToken = null;
    await _storage.delete(_tokenKey);
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? query,
    bool authenticated = true,
  }) => _send('GET', path, query: query, authenticated: authenticated);

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) => _send('POST', path, body: body, authenticated: authenticated);

  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) => _send('PUT', path, body: body, authenticated: authenticated);

  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) => _send('PATCH', path, body: body, authenticated: authenticated);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> uploadPhoto(XFile photo) async {
    final request = http.MultipartRequest('POST', _uri('/profile/photo'));
    _addAuthorization(request.headers);
    request.files.add(
      http.MultipartFile.fromBytes(
        'photo',
        await photo.readAsBytes(),
        filename: photo.name,
      ),
    );
    final streamed = await _http.send(request).timeout(_timeout);
    final response = await http.Response.fromStream(streamed);
    return _decode(response);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) {
      headers['Content-Type'] = 'application/json; charset=utf-8';
    }
    if (authenticated) {
      _addAuthorization(headers);
    }
    final request = http.Request(method, _uri(path, query));
    request.headers.addAll(headers);
    if (body != null) {
      request.body = jsonEncode(body);
    }
    final streamed = await _http.send(request).timeout(_timeout);
    return _decode(
      await http.Response.fromStream(streamed),
      authenticated: authenticated,
    );
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$_baseUrl${path.startsWith('/') ? path : '/$path'}');
    return query == null ? uri : uri.replace(queryParameters: query);
  }

  void _addAuthorization(Map<String, String> headers) {
    final token = _accessToken;
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
  }

  bool _isLoopback(String? host) =>
      {'localhost', '127.0.0.1', '10.0.2.2'}.contains(host);

  Future<dynamic> _decode(
    http.Response response, {
    bool authenticated = true,
  }) async {
    dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw ApiException(
        'The server returned an invalid response (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw ApiException(
        'The server returned an unexpected response.',
        statusCode: response.statusCode,
      );
    }
    final errors = decoded['errors'] is Map<String, dynamic>
        ? decoded['errors'] as Map<String, dynamic>
        : const <String, dynamic>{};
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] != true) {
      if (response.statusCode == 401 && authenticated && _accessToken != null) {
        await clearToken();
        onUnauthorized?.call();
      }
      throw ApiException(
        decoded['message']?.toString() ?? 'The request could not be completed.',
        statusCode: response.statusCode,
        errors: errors,
      );
    }
    return decoded['data'];
  }

  void close() => _http.close();
}
