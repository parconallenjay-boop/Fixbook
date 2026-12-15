import 'package:flutter/foundation.dart';

import 'api_client.dart';

class SessionController extends ChangeNotifier {
  SessionController(this.api) {
    api.onUnauthorized = _expireSession;
  }

  final ApiClient api;
  Map<String, dynamic>? _user;
  String? startupMessage;
  bool isInitializing = true;

  Map<String, dynamic>? get user => _user;
  bool get isSignedIn => _user != null;

  Future<void> initialize() async {
    try {
      await api.initialize();
      if (api.accessToken != null) {
        final response = await api.get('/auth/me');
        _user = Map<String, dynamic>.from(response['user'] as Map);
      }
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await api.clearToken();
      } else {
        startupMessage = error.message;
      }
    } catch (error) {
      startupMessage = 'Could not connect to the FixBook server: $error';
    } finally {
      isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    final data = await api.post(
      '/auth/login',
      authenticated: false,
      body: {'email': email.trim(), 'password': password},
    );
    await _acceptSession(data);
  }

  Future<void> register(Map<String, dynamic> details) async {
    final data = await api.post(
      '/auth/register',
      authenticated: false,
      body: details,
    );
    await _acceptSession(data);
  }

  Future<void> _acceptSession(dynamic data) async {
    final response = Map<String, dynamic>.from(data as Map);
    await api.saveToken(response['access_token'] as String);
    _user = Map<String, dynamic>.from(response['user'] as Map);
    startupMessage = null;
    notifyListeners();
  }

  Future<void> updateBaseUrl(String value) async {
    await api.setBaseUrl(value);
    _user = null;
    startupMessage = null;
    notifyListeners();
  }

  void updateUser(Map<String, dynamic> user) {
    _user = user;
    notifyListeners();
  }

  Future<void> logout() async {
    Object? requestError;
    try {
      await api.post('/auth/logout');
    } catch (error) {
      requestError = error;
    }
    await api.clearToken();
    _user = null;
    notifyListeners();
    if (requestError != null) {
      throw ApiException(
        'Signed out on this device, but the server could not revoke the token: '
        '$requestError',
      );
    }
  }

  void _expireSession() {
    _user = null;
    startupMessage = 'Your session has expired. Sign in again.';
    notifyListeners();
  }
}
