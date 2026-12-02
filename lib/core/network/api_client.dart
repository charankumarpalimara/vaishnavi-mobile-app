import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'api_endpoints.dart';
import 'api_response.dart';

/// Advanced, centralized HTTP client with unified error handling,
/// token management, and structured response parsing.
class ApiClient {
  static final ApiClient instance = ApiClient._internal();
  ApiClient._internal();

  final http.Client _httpClient = http.Client();
  String? _authToken;

  /// Update active authorization token (JWT)
  void setAuthToken(String? token) {
    _authToken = token;
  }

  /// Default headers attached to every outgoing HTTP request
  Map<String, String> _buildHeaders(Map<String, String>? customHeaders) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (_authToken != null && _authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_authToken';
    }

    if (customHeaders != null) {
      headers.addAll(customHeaders);
    }

    return headers;
  }

  /// Resolves the absolute URI with optional query parameters
  Uri _buildUri(String endpoint, [Map<String, dynamic>? queryParams]) {
    final baseUrl = ApiEndpoints.baseUrl.endsWith('/')
        ? ApiEndpoints.baseUrl.substring(0, ApiEndpoints.baseUrl.length - 1)
        : ApiEndpoints.baseUrl;

    final cleanEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final fullUrl = '$baseUrl$cleanEndpoint';

    final uri = Uri.parse(fullUrl);
    if (queryParams == null || queryParams.isEmpty) {
      return uri;
    }

    final sanitizedParams = <String, String>{};
    queryParams.forEach((key, value) {
      if (value != null) {
        sanitizedParams[key] = value.toString();
      }
    });

    return uri.replace(queryParameters: sanitizedParams);
  }

  /// Executes an HTTP GET request
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 20),
    T Function(dynamic data)? fromJson,
  }) async {
    final uri = _buildUri(endpoint, queryParams);
    return _sendRequest<T>(
      () => _httpClient.get(uri, headers: _buildHeaders(headers)),
      uri: uri,
      method: 'GET',
      timeout: timeout,
      fromJson: fromJson,
    );
  }

  /// Executes an HTTP POST request
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 25),
    T Function(dynamic data)? fromJson,
  }) async {
    final uri = _buildUri(endpoint, queryParams);
    final encodedBody = body != null ? jsonEncode(body) : null;

    return _sendRequest<T>(
      () => _httpClient.post(
        uri,
        headers: _buildHeaders(headers),
        body: encodedBody,
      ),
      uri: uri,
      method: 'POST',
      requestBody: encodedBody,
      timeout: timeout,
      fromJson: fromJson,
    );
  }

  /// Executes an HTTP PUT / PATCH request
  Future<ApiResponse<T>> patch<T>(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 25),
    T Function(dynamic data)? fromJson,
  }) async {
    final uri = _buildUri(endpoint);
    final encodedBody = body != null ? jsonEncode(body) : null;

    return _sendRequest<T>(
      () => _httpClient.patch(
        uri,
        headers: _buildHeaders(headers),
        body: encodedBody,
      ),
      uri: uri,
      method: 'PATCH',
      requestBody: encodedBody,
      timeout: timeout,
      fromJson: fromJson,
    );
  }

  /// Executes an HTTP DELETE request
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 20),
    T Function(dynamic data)? fromJson,
  }) async {
    final uri = _buildUri(endpoint);

    return _sendRequest<T>(
      () => _httpClient.delete(uri, headers: _buildHeaders(headers)),
      uri: uri,
      method: 'DELETE',
      timeout: timeout,
      fromJson: fromJson,
    );
  }

  /// Executes a multipart file upload (POST or PATCH)
  Future<ApiResponse<T>> uploadFile<T>(
    String endpoint, {
    required String filePath,
    String method = 'POST',
    String fieldName = 'image',
    Map<String, String>? fields,
    Duration timeout = const Duration(seconds: 45),
    T Function(dynamic data)? fromJson,
  }) async {
    final uri = _buildUri(endpoint);
    return _sendRequest<T>(
      () async {
        final request = http.MultipartRequest(method, uri);
        request.headers['Accept'] = 'application/json';
        if (_authToken != null && _authToken!.isNotEmpty) {
          request.headers['Authorization'] = 'Bearer $_authToken';
        }
        if (fields != null && fields.isNotEmpty) {
          request.fields.addAll(fields);
        }
        request.files.add(await http.MultipartFile.fromPath(fieldName, filePath));
        final streamed = await request.send().timeout(timeout);
        return http.Response.fromStream(streamed);
      },
      uri: uri,
      method: '$method (MULTIPART)',
      timeout: timeout,
      fromJson: fromJson,
    );
  }

  /// Internal request pipeline with timeout, status code & network error mapping
  Future<ApiResponse<T>> _sendRequest<T>(
    Future<http.Response> Function() requestSender, {
    required Uri uri,
    required String method,
    required Duration timeout,
    String? requestBody,
    T Function(dynamic data)? fromJson,
  }) async {
    final stopwatch = Stopwatch()..start();
    debugPrint('🌐 ─────────────────────────────────────────────────────────────');
    debugPrint('➡️  [API REQUEST] $method $uri');
    if (requestBody != null && requestBody.isNotEmpty) {
      debugPrint('📦 [PAYLOAD]: $requestBody');
    }

    try {
      final response = await requestSender().timeout(timeout);
      stopwatch.stop();

      final statusCode = response.statusCode;
      final responseBody = response.body.trim();

      debugPrint('⬅️  [API RESPONSE] $method $uri ($statusCode) [${stopwatch.elapsedMilliseconds}ms]');
      debugPrint('📄 [RESPONSE DATA]: $responseBody');
      debugPrint('─────────────────────────────────────────────────────────────');

      if (responseBody.isEmpty) {
        return ApiResponse<T>(
          success: statusCode >= 200 && statusCode < 300,
          statusCode: statusCode,
        );
      }

      dynamic decodedJson;
      try {
        decodedJson = jsonDecode(responseBody);
      } catch (_) {
        decodedJson = {'data': responseBody};
      }

      if (decodedJson is Map<String, dynamic>) {
        return ApiResponse<T>.fromJson(
          decodedJson,
          statusCode: statusCode,
          fromJson: fromJson,
        );
      }

      // If array root
      return ApiResponse<T>(
        success: statusCode >= 200 && statusCode < 300,
        data: fromJson != null ? fromJson(decodedJson) : decodedJson as T?,
        statusCode: statusCode,
      );
    } on SocketException catch (e) {
      stopwatch.stop();
      debugPrint('❌ [API SOCKET ERROR] $method $uri [${stopwatch.elapsedMilliseconds}ms]: $e');
      return ApiResponse<T>.failure(
        message: 'No internet connection. Please check your network and try again.',
      );
    } on TimeoutException catch (e) {
      stopwatch.stop();
      debugPrint('❌ [API TIMEOUT] $method $uri [${stopwatch.elapsedMilliseconds}ms]: $e');
      return ApiResponse<T>.failure(
        message: 'Request timed out after ${timeout.inSeconds} seconds. Server may be spinning up.',
      );
    } on http.ClientException catch (e) {
      stopwatch.stop();
      debugPrint('❌ [API CLIENT ERROR] $method $uri [${stopwatch.elapsedMilliseconds}ms]: ${e.message}');
      return ApiResponse<T>.failure(message: e.message);
    } catch (e) {
      stopwatch.stop();
      debugPrint('❌ [API UNEXPECTED ERROR] $method $uri [${stopwatch.elapsedMilliseconds}ms]: $e');
      return ApiResponse<T>.failure(message: e.toString());
    }
  }
}
