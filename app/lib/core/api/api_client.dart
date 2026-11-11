import 'dart:async';

import 'package:dio/dio.dart';

/// API xatosi. Tarmoq xatosi: `code == 'network_error'`, `status == 0` (web/lib/api/client.ts bilan bir xil).
class ApiException implements Exception {
  const ApiException(this.status, this.code, [this.message = '', this.details]);

  final int status;
  final String code;
  final String message;
  final Map<String, dynamic>? details;

  bool get isNetwork => code == 'network_error';
  bool get isUnauthorized => status == 401;

  @override
  String toString() => 'ApiException($status, $code, $message)';
}

/// Go API mijozi: `Authorization: Bearer` (D-62). 401 — token o‘chiriladi ([onUnauthorized]).
/// GET so‘rovlar aloqa uzilganda 2 marta qayta uriniladi (APP_TZ §7).
class ApiClient {
  ApiClient({required String baseUrl, required this.tokenReader, this.onUnauthorized, Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: '$baseUrl/api/v1',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 20),
              headers: {'Accept': 'application/json'},
              validateStatus: (_) => true,
            ));

  final Dio _dio;
  final String? Function() tokenReader;
  final void Function()? onUnauthorized;

  static const _retryDelays = [Duration(milliseconds: 600), Duration(milliseconds: 1500)];

  Future<dynamic> get(String path, {Map<String, Object?>? query}) => _send('GET', path, query: query);
  Future<dynamic> post(String path, {Object? body, Map<String, String>? headers}) => _send('POST', path, body: body ?? const {}, headers: headers);
  Future<dynamic> patch(String path, {Object? body}) => _send('PATCH', path, body: body ?? const {});
  Future<dynamic> put(String path, {Object? body}) => _send('PUT', path, body: body);
  Future<dynamic> delete(String path, {Object? body}) => _send('DELETE', path, body: body);

  Future<dynamic> _send(String method, String path, {Map<String, Object?>? query, Object? body, Map<String, String>? headers}) async {
    final q = query == null ? null : {for (final e in query.entries) if (e.value != null) e.key: e.value};
    for (var attempt = 0;; attempt++) {
      final token = tokenReader();
      try {
        final res = await _dio.request<dynamic>(
          path,
          queryParameters: q,
          data: body,
          options: Options(method: method, headers: {
            if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
            if (body != null) 'Content-Type': 'application/json',
            ...?headers,
          }),
        );
        final status = res.statusCode ?? 0;
        if (status >= 200 && status < 300) return res.data;
        final data = res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : const <String, dynamic>{};
        if (status == 401 && token != null) onUnauthorized?.call();
        throw ApiException(
          status,
          data['error'] is String ? data['error'] as String : (status >= 500 ? 'internal_error' : 'unknown'),
          data['message'] is String ? data['message'] as String : '',
          data['details'] is Map<String, dynamic> ? data['details'] as Map<String, dynamic> : null,
        );
      } on DioException catch (_) {
        if (method == 'GET' && attempt < _retryDelays.length) {
          await Future<void>.delayed(_retryDelays[attempt]);
          continue;
        }
        throw const ApiException(0, 'network_error', 'network');
      }
    }
  }
}
