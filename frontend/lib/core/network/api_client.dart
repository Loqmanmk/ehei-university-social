import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'api_exception.dart';
import 'session_store.dart';

class ApiClient {
  ApiClient({
    required AppConfig config,
    SessionStore? sessionStore,
    http.Client? client,
  }) : _baseUrl = config.apiBaseUrl,
       _sessionStore = sessionStore ?? const SessionStore(),
       _client = client ?? http.Client();

  final String _baseUrl;
  final SessionStore _sessionStore;
  final http.Client _client;

  Future<http.Response> get(String path) => _send('GET', path);

  Future<http.Response> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<http.Response> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<http.Response> delete(String path, {Object? body}) =>
      _send('DELETE', path, body: body);

  void close() => _client.close();

  Future<http.Response> _send(
    String method,
    String path, {
    Object? body,
  }) async {
    final token = await _sessionStore.readAccessToken();
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final request = http.Request(method, Uri.parse('$_baseUrl$path'))
      ..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);

    final response = await _client.send(request).then(http.Response.fromStream);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        statusCode: response.statusCode,
        message: _errorMessage(response),
      );
    }
    return response;
  }

  String _errorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['message'] != null) {
        return decoded['message'].toString();
      }
    } on FormatException {
      // Fall through to a generic message for non-JSON responses.
    }
    return 'Request failed with status ${response.statusCode}';
  }
}
