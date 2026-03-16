import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'constants/app_constants.dart';

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  String? _token;

  void setToken(String? token) => _token = token;

  Map<String, String> _headers() {
    final headers = <String, String>{'Content-Type': 'application/json'};
    final token = _token;
    if (token != null) headers['Authorization'] = 'Bearer $token';
    return headers;
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    return Uri.parse('${AppConstants.apiBaseUrl}$path')
        .replace(queryParameters: query?.map((k, v) => MapEntry(k, '$v')));
  }

  Future<http.Response> get(String path, {Map<String, dynamic>? query}) async {
    final response = await _client.get(_uri(path, query), headers: _headers());
    _log(response);
    return response;
  }

  Future<http.Response> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? query,
  }) async {
    final response = await _client.post(
      _uri(path, query),
      headers: _headers(),
      body: body != null ? jsonEncode(body) : null,
    );
    _log(response);
    return response;
  }

  void _log(http.Response response) {
    if (!kDebugMode) return;
    debugPrint(
      'API ${response.request?.method} ${response.request?.url} '
      '→ ${response.statusCode}: ${response.body}',
    );
  }
}

