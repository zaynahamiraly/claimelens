// File purpose: Sends API requests, stores session tokens, refreshes expired tokens, and checks server addresses.

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

import '../config/api_config.dart';

// Defines the api client used in this part of the app.
class ApiClient {
  ApiClient()
      : dio = Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 120),
            headers: {'Accept': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(onRequest: _onRequest, onError: _onError),
    );
  }

  final Dio dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  String? _accessToken;
  String? _refreshToken;
  Future<bool>? _refreshOperation;
  void Function()? onSessionExpired;

  bool get hasSession => _accessToken != null && _refreshToken != null;
  // Request fresh tokens using the saved refresh token.
  Future<bool> refreshSession() => _refresh();

  // Load the saved connection and session before using this service.
  Future<void> initialise() async {
    final savedServer = await _storage.read(key: 'server_url');
    final previousBuildServer = await _storage.read(key: 'build_server_url');
    // A newly installed build may move from USB to an internet API. Do not let
    // an older saved development address override that build's configuration.
    final buildChanged = previousBuildServer != ApiConfig.baseUrl;
    final server =
        buildChanged ? ApiConfig.baseUrl : savedServer ?? ApiConfig.baseUrl;
    if (savedServer != null && savedServer != server) {
      await clearSession();
    }
    await _storage.write(key: 'build_server_url', value: ApiConfig.baseUrl);
    await _storage.write(key: 'server_url', value: server);
    dio.options.baseUrl = server;
    _accessToken = await _storage.read(key: 'access_token');
    _refreshToken = await _storage.read(key: 'refresh_token');
  }

  // Keep the current session tokens in memory and encrypted device storage.
  Future<void> saveSession(String accessToken, String refreshToken) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    await Future.wait([
      _storage.write(key: 'access_token', value: accessToken),
      _storage.write(key: 'refresh_token', value: refreshToken),
    ]);
  }

  // Remove session tokens from memory and encrypted device storage.
  Future<void> clearSession() async {
    _accessToken = null;
    _refreshToken = null;
    await Future.wait([
      _storage.delete(key: 'access_token'),
      _storage.delete(key: 'refresh_token')
    ]);
  }

  // Add the saved access token to protected API requests.
  void _onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_accessToken != null) {
      options.headers['Authorization'] = 'Bearer $_accessToken';
    }
    handler.next(options);
  }

  // Refresh an expired session and retry the failed request only once.
  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final request = error.requestOptions;
    if (error.response?.statusCode != 401 ||
        request.extra['retried'] == true ||
        _refreshToken == null ||
        request.path.contains('/auth/')) {
      handler.next(error);
      return;
    }
    _refreshOperation ??= _refresh();
    final refreshed = await _refreshOperation!;
    _refreshOperation = null;
    if (!refreshed) {
      handler.next(error);
      return;
    }
    request.headers['Authorization'] = 'Bearer $_accessToken';
    request.extra['retried'] = true;
    // A multipart body has already been read on the first attempt; recreate it for retry.
    if (request.data is FormData) {
      request.data = (request.data as FormData).clone();
    }
    try {
      handler.resolve(await dio.fetch<dynamic>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  // Exchange the refresh token and clear the session only when the server rejects it.
  Future<bool> _refresh() async {
    try {
      final response = await Dio(BaseOptions(baseUrl: dio.options.baseUrl))
          .post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refresh_token': _refreshToken},
      );
      final data = response.data!;
      await saveSession(
        data['access_token'] as String,
        data['refresh_token'] as String,
      );
      return true;
    } catch (exception) {
      final status =
          exception is DioException ? exception.response?.statusCode : null;
      if ([400, 401, 403].contains(status)) {
        await clearSession();
        onSessionExpired?.call();
      }
      return false;
    }
  }

  // Check the URL and server health before saving a different API connection.
  Future<void> configureServer(String value) async {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        !['https', 'http'].contains(uri.scheme)) {
      throw Exception('Enter a valid server URL.');
    }
    final host = uri.host;
    final local = host == 'localhost' ||
        host == '127.0.0.1' ||
        host.startsWith('10.') ||
        host.startsWith('192.168.') ||
        RegExp(r'^172\.(1[6-9]|2[0-9]|3[01])\.').hasMatch(host);
    if (uri.scheme != 'https' && !(kDebugMode && local)) {
      throw Exception('Internet connections must use HTTPS.');
    }
    final base = uri.replace(path: '/api/v1').toString();
    final health = await Dio().get<Map<String, dynamic>>('$base/health',
        options: Options(receiveTimeout: const Duration(seconds: 15)));
    if (!['ClaimLens API', 'claimelens API']
        .contains(health.data?['service'])) {
      throw Exception('This address is not a ClaimLens server.');
    }
    await clearSession();
    await _storage.write(key: 'server_url', value: base);
    dio.options.baseUrl = base;
  }
}

// Convert connection and server failures into text the user can understand.
String readableApiError(Object error) {
  if (error is TimeoutException) {
    return error.message ?? 'The request took too long. Please try again.';
  }
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['detail'] != null) {
      final detail = data['detail'];
      if (detail is List) {
        return detail
            .whereType<Map>()
            .map(
                (entry) => entry['msg']?.toString() ?? 'Check the form fields.')
            .join('\n');
      }
      return detail.toString();
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout) {
      return 'Cannot reach the ClaimLens server. Check the API address and your connection.';
    }
    return error.message ?? 'The request could not be completed.';
  }
  return error.toString().replaceFirst('Exception: ', '');
}
