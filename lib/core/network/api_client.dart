import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../constants/api_config.dart';
import 'api_exception.dart';

typedef TokenProvider = String? Function();

class ApiClient {
  ApiClient({
    http.Client? httpClient,
    this._tokenProvider,
    this.baseUrl = ApiConfig.baseUrl,
    this.timeout = ApiConfig.requestTimeout,
  }) : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;
  final TokenProvider? _tokenProvider;
  final String baseUrl;
  final Duration timeout;

  Future<dynamic> get(String path, {bool requiresAuth = false}) {
    return _send(
      method: 'GET',
      path: path,
      requiresAuth: requiresAuth,
    );
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    bool requiresAuth = false,
  }) {
    return _send(
      method: 'POST',
      path: path,
      body: body,
      requiresAuth: requiresAuth,
    );
  }

  Future<dynamic> put(
    String path, {
    Object? body,
    bool requiresAuth = false,
  }) {
    return _send(
      method: 'PUT',
      path: path,
      body: body,
      requiresAuth: requiresAuth,
    );
  }

  Future<void> delete(String path, {bool requiresAuth = false}) async {
    await _send(
      method: 'DELETE',
      path: path,
      requiresAuth: requiresAuth,
    );
  }

  Future<dynamic> _send({
    required String method,
    required String path,
    Object? body,
    required bool requiresAuth,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = _buildHeaders(requiresAuth: requiresAuth);
    final encodedBody = body != null ? jsonEncode(body) : null;

    try {
      final http.Response response = switch (method) {
        'GET' => await _httpClient.get(uri, headers: headers).timeout(timeout),
        'POST' => await _httpClient
            .post(uri, headers: headers, body: encodedBody)
            .timeout(timeout),
        'PUT' => await _httpClient
            .put(uri, headers: headers, body: encodedBody)
            .timeout(timeout),
        'DELETE' =>
          await _httpClient.delete(uri, headers: headers).timeout(timeout),
        _ => throw UnsupportedError('Método HTTP no soportado: $method'),
      };

      return _handleResponse(response);
    } on TimeoutException {
      throw const ApiException(
        message:
            'Tiempo de espera agotado. El servidor puede estar iniciando, intenta nuevamente.',
        isTimeout: true,
        isNetworkError: true,
      );
    } on SocketException {
      throw const ApiException(
        message: 'Sin conexión a internet o servidor inaccesible.',
        isNetworkError: true,
      );
    } on http.ClientException catch (e) {
      throw ApiException(
        message: 'Error de conexión: ${e.message}',
        isNetworkError: true,
      );
    }
  }

  Map<String, String> _buildHeaders({required bool requiresAuth}) {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json',
    };

    if (requiresAuth) {
      final token = _tokenProvider?.call();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  dynamic _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    final rawBody = response.bodyBytes.isEmpty
        ? ''
        : utf8.decode(response.bodyBytes, allowMalformed: true);

    if (statusCode >= 200 && statusCode < 300) {
      if (rawBody.trim().isEmpty) return null;
      return jsonDecode(rawBody);
    }

    throw ApiException(
      statusCode: statusCode,
      message: _extractErrorMessage(statusCode, rawBody),
    );
  }

  String _extractErrorMessage(int statusCode, String rawBody) {
    if (rawBody.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawBody);
        if (decoded is Map<String, dynamic>) {
          final msg = decoded['message']?.toString();
          if (msg != null && msg.trim().isNotEmpty) {
            return msg;
          }
        }
      } catch (_) {
        // Fallback to HTTP status message below.
      }
    }

    return switch (statusCode) {
      400 => 'Datos inválidos en la solicitud.',
      401 => 'Autenticación requerida o credenciales inválidas.',
      403 => 'No tienes permisos suficientes para realizar esta acción.',
      404 => 'El recurso solicitado no fue encontrado.',
      409 => 'Conflicto: el recurso ya existe.',
      >= 500 => 'Error interno en el servidor ($statusCode).',
      _ => 'Error inesperado ($statusCode).',
    };
  }
}
