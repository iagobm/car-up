import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

class ApiClient {
  ApiClient({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  static const String _defaultBaseUrl = 'http://localhost:8080';
  final http.Client _httpClient;

  String? _accessToken;

  String get baseUrl =>
      const String.fromEnvironment('CARUP_API_BASE_URL', defaultValue: _defaultBaseUrl);

  void setAccessToken(String? value) {
    _accessToken = value;
  }

  Uri buildUri(String path, [Map<String, String?>? queryParameters]) {
    final normalizedBase = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$normalizedBase$normalizedPath');

    if (queryParameters == null) {
      return uri;
    }

    final filtered = <String, String>{
      for (final entry in queryParameters.entries)
        if ((entry.value ?? '').trim().isNotEmpty) entry.key: entry.value!.trim(),
    };

    return uri.replace(queryParameters: filtered.isEmpty ? null : filtered);
  }

  String resolveUrl(String pathOrUrl) {
    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return pathOrUrl;
    }

    return buildUri(pathOrUrl).toString();
  }

  Future<dynamic> getJson(String path, {Map<String, String?>? queryParameters}) async {
    final response = await _httpClient.get(
      buildUri(path, queryParameters),
      headers: _headers(includeJson: false),
    );

    return _parseResponse(response);
  }

  Future<dynamic> postJson(String path, Map<String, dynamic> body) async {
    final response = await _httpClient.post(
      buildUri(path),
      headers: _headers(),
      body: jsonEncode(body),
    );

    return _parseResponse(response);
  }

  Future<dynamic> postMultipart(
    String path, {
    required Map<String, String> fields,
    http.MultipartFile? file,
  }) async {
    final request = http.MultipartRequest('POST', buildUri(path))
      ..headers.addAll(_headers(includeJson: false))
      ..fields.addAll(fields);

    if (file != null) {
      request.files.add(file);
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _parseResponse(response);
  }

  Map<String, String> _headers({bool includeJson = true}) {
    final headers = <String, String>{};

    if (includeJson) {
      headers['Content-Type'] = 'application/json';
      headers['Accept'] = 'application/json';
    }

    if (_accessToken?.isNotEmpty ?? false) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }

    return headers;
  }

  dynamic _parseResponse(http.Response response) {
    final hasBody = response.body.trim().isNotEmpty;
    final dynamic decoded = hasBody ? jsonDecode(response.body) : null;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    throw ApiException(_extractErrorMessage(decoded) ?? 'Falha na comunicacao com a API.', statusCode: response.statusCode);
  }

  String? _extractErrorMessage(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      final message = decoded['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message;
      }
    }

    return null;
  }
}
