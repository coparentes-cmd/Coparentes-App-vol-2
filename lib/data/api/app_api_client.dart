import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../utils/client_platform.dart';
import 'api_client_factory.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final Map<String, dynamic>? data;

  const ApiException(this.statusCode, this.message, {this.data});

  @override
  String toString() => 'ApiException($statusCode, $message)';
}

/// Write may have succeeded on the server; do not offline-queue a duplicate.
class AmbiguousWriteException implements Exception {
  final String message;
  const AmbiguousWriteException([
    this.message =
        'Nie wiadomo, czy zapisano. Odśwież listę i sprawdź, zanim spróbujesz ponownie.',
  ]);

  @override
  String toString() => message;
}

class AppApiClient {
  static const _requestTimeout = Duration(seconds: 12);

  /// Large base64 uploads (documents / receipts / chat attachments).
  static const uploadTimeout = Duration(seconds: 90);

  /// Fired only for session-auth failures (`invalid_session` / `missing_token`),
  /// never for other 401s such as `invalid_credentials`.
  void Function()? onUnauthorizedSession;

  final String baseUrl;
  final http.Client _httpClient;
  String? _token;
  String? _trustedDeviceToken;

  AppApiClient({
    required this.baseUrl,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? createApiHttpClient();

  void setToken(String? token) {
    _token = token;
  }

  void setTrustedDeviceToken(String? token) {
    _trustedDeviceToken = token;
  }

  void dispose() {
    _httpClient.close();
  }

  /// True for clear connectivity failures that mean the request never reached
  /// (or was not applied by) the server.
  ///
  /// [TimeoutException] is excluded: the write may already have succeeded.
  bool isNetworkError(Object error) {
    if (error is ApiException) return false;
    if (error is TimeoutException) return false;
    if (error is AmbiguousWriteException) return false;
    if (error is http.ClientException) return true;
    final name = error.runtimeType.toString();
    return name.contains('SocketException') ||
        name.contains('HttpException') ||
        name.contains('HandshakeException');
  }

  void _maybeNotifyUnauthorized(int statusCode, String message) {
    if (statusCode != 401) {
      return;
    }
    if (message == 'invalid_session' || message == 'missing_token') {
      onUnauthorizedSession?.call();
    }
  }

  Future<Map<String, dynamic>> getJson(String path) async {
    final response = await _httpClient
        .get(
          Uri.parse('$baseUrl$path'),
          headers: _headers(),
        )
        .timeout(_requestTimeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body, {
    Duration? timeout,
    Map<String, String>? extraHeaders,
  }) async {
    final response = await _httpClient
        .post(
          Uri.parse('$baseUrl$path'),
          headers: _headers(extra: extraHeaders),
          body: jsonEncode(body),
        )
        .timeout(timeout ?? _requestTimeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> patchJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await _httpClient
        .patch(
          Uri.parse('$baseUrl$path'),
          headers: _headers(),
          body: jsonEncode(body),
        )
        .timeout(_requestTimeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> putJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await _httpClient
        .put(
          Uri.parse('$baseUrl$path'),
          headers: _headers(),
          body: jsonEncode(body),
        )
        .timeout(_requestTimeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final response = await _httpClient
        .delete(
          Uri.parse('$baseUrl$path'),
          headers: _headers(),
          body: body == null ? null : jsonEncode(body),
        )
        .timeout(_requestTimeout);
    return _decode(response);
  }

  Future<void> postEmpty(String path) async {
    final response = await _httpClient
        .post(
          Uri.parse('$baseUrl$path'),
          headers: _headers(),
        )
        .timeout(_requestTimeout);
    if (response.statusCode >= 400) {
      final message = _parseError(response.body);
      _maybeNotifyUnauthorized(response.statusCode, message);
      throw ApiException(response.statusCode, message);
    }
  }

  Future<bool> pingHealth() async {
    try {
      final response = await _httpClient
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 8));

      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Map<String, String> _headers({Map<String, String>? extra}) {
    return {
      'Content-Type': 'application/json',
      'X-Client-Platform': clientPlatformHeader(),
      if (_token != null) 'Authorization': 'Bearer $_token',
      if (_trustedDeviceToken != null && _trustedDeviceToken!.isNotEmpty)
        'X-Trusted-Device-Token': _trustedDeviceToken!,
      ...?extra,
    };
  }

  Map<String, dynamic> _decode(http.Response response) {
    dynamic decoded;
    if (response.body.isEmpty) {
      decoded = <String, dynamic>{};
    } else {
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        throw ApiException(response.statusCode, 'invalid_json');
      }
    }

    if (decoded is! Map<String, dynamic>) {
      if (decoded is Map) {
        decoded = Map<String, dynamic>.from(decoded);
      } else {
        throw ApiException(response.statusCode, 'invalid_response');
      }
    }

    final data = decoded;

    if (response.statusCode >= 400) {
      final message = data['error'] as String? ?? 'request_failed';
      _maybeNotifyUnauthorized(response.statusCode, message);
      throw ApiException(response.statusCode, message, data: data);
    }
    return data;
  }

  String _parseError(String body) {
    if (body.isEmpty) {
      return 'request_failed';
    }
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['error'] is String) {
        return decoded['error'] as String;
      }
    } catch (_) {}
    return 'request_failed';
  }
}
