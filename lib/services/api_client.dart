import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../config/api_config.dart';

/// Thin wrapper around the [http] package that provides:
/// - Base URL injection from [ApiConfig]
/// - Connection-level timeout (10 s) so a dead server never blocks the UI
/// - Per-request timeout (30 s) for slow responses
/// - Consistent error handling with Indonesian messages
/// - JSON encoding/decoding
class ApiClient {
  final http.Client _client;
  final String _baseUrl;

  ApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? _createDefaultClient(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  /// Creates an HTTP client with a 10-second connection timeout.
  ///
  /// This prevents the app from hanging indefinitely when the backend is
  /// unreachable — after 10 s the connection attempt is aborted and a
  /// user-friendly error is shown instead of a permanent loading spinner.
  static http.Client _createDefaultClient() {
    final ioClient = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    return IOClient(ioClient);
  }

  // ── GET ────────────────────────────────────────────────────

  Future<dynamic> get(String path, {Map<String, String>? queryParams}) async {
    final uri = _buildUri(path, queryParams);
    try {
      final response = await _client
          .get(uri, headers: _headers())
          .timeout(ApiConfig.timeout);
      return _handleResponse(response);
    } on SocketException {
      throw const ApiException(
        statusCode: 0,
        message:
            'Tidak dapat terhubung ke server. '
            'Periksa koneksi internet Anda.',
      );
    } on TimeoutException {
      throw const ApiException(
        statusCode: 0,
        message: 'Koneksi ke server terlalu lama. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        statusCode: 0,
        message:
            'Tidak dapat terhubung ke server. '
            'Periksa koneksi internet Anda.',
      );
    }
  }

  // ── POST ───────────────────────────────────────────────────

  Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    final uri = _buildUri(path);
    try {
      final response = await _client
          .post(
            uri,
            headers: _headers(),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConfig.timeout);
      return _handleResponse(response);
    } on SocketException {
      throw const ApiException(
        statusCode: 0,
        message:
            'Tidak dapat terhubung ke server. '
            'Periksa koneksi internet Anda.',
      );
    } on TimeoutException {
      throw const ApiException(
        statusCode: 0,
        message: 'Koneksi ke server terlalu lama. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        statusCode: 0,
        message:
            'Tidak dapat terhubung ke server. '
            'Periksa koneksi internet Anda.',
      );
    }
  }

  // ── Helpers ────────────────────────────────────────────────

  Uri _buildUri(String path, [Map<String, String>? queryParams]) {
    final uri = Uri.parse('$_baseUrl$path');
    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams);
    }
    return uri;
  }

  Map<String, String> _headers() {
    return {'Content-Type': 'application/json', 'Accept': 'application/json'};
  }

  dynamic _handleResponse(http.Response response) {
    final statusCode = response.statusCode;

    if (statusCode >= 200 && statusCode < 300) {
      if (response.body.isEmpty) return null;
      try {
        return jsonDecode(response.body);
      } catch (_) {
        return response.body;
      }
    }

    // Map status codes to user-friendly Indonesian messages.
    final message = switch (statusCode) {
      400 => 'Permintaan tidak valid.',
      401 => 'Anda harus login terlebih dahulu.',
      403 => 'Anda tidak memiliki akses.',
      404 => 'Data tidak ditemukan.',
      409 => 'Terjadi konflik data.',
      500 => 'Terjadi kesalahan pada server.',
      _ => 'Terjadi kesalahan (kode: $statusCode).',
    };

    throw ApiException(statusCode: statusCode, message: message);
  }

  void dispose() {
    _client.close();
  }
}

/// Structured API exception carrying an HTTP status code and a
/// user-friendly Indonesian message.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException({required this.statusCode, required this.message});

  @override
  String toString() => message;
}
