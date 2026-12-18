import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthApi {
  AuthApi({http.Client? client}) : _client = client ?? http.Client();

  static const _baseUrl = String.fromEnvironment(
    'REVIEWSENSE_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080/api/v1',
  );

  final http.Client _client;

  Future<void> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password, 'fullName': fullName}),
    );
    if (response.statusCode != 201) throw _apiException(response);
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode != 200) throw _apiException(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return AuthSession.fromJson(data);
  }

  Future<void> logout(String refreshToken) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/auth/logout'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'refreshToken': refreshToken}),
    );
    if (response.statusCode != 204) throw _apiException(response);
  }

  void close() => _client.close();

  AuthApiException _apiException(http.Response response) {
    var message = 'Request failed (${response.statusCode}). Please try again.';
    if (response.body.isNotEmpty) {
      try {
        final body = jsonDecode(response.body);
        if (body is Map<String, dynamic>) {
          for (final key in ['message', 'detail', 'title']) {
            final value = body[key];
            if (value is String && value.isNotEmpty) {
              message = value;
              break;
            }
          }
        } else if (body is String) {
          message = body;
        }
      } on FormatException {
        message = response.body;
      }
    }
    return AuthApiException(message);
  }
}

class AuthApiException implements Exception {
  const AuthApiException(this.message);

  final String message;
}

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final AuthUser user;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class AuthUser {
  const AuthUser({required this.email, required this.fullName});

  final String email;
  final String fullName;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      email: json['email'] as String,
      fullName: json['fullName'] as String,
    );
  }
}
