import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:xraiappv2/api/api_endpoints.dart';
import 'package:xraiappv2/api/api_exception.dart';
import 'package:xraiappv2/api/token_storage.dart';

enum ApiBackend { core, partner }

class ApiClient {
  ApiClient._({required this._tokenStorage, Dio? dio})
    : dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: _withTrailingSlash(coreBaseUrl),
              connectTimeout: const Duration(seconds: 30),
              sendTimeout: const Duration(seconds: 30),
              receiveTimeout: const Duration(seconds: 30),
              headers: {
                Headers.acceptHeader: Headers.jsonContentType,
                Headers.contentTypeHeader: Headers.jsonContentType,
              },
            ),
          ) {
    this.dio.interceptors.add(
      InterceptorsWrapper(onRequest: _onRequest, onError: _onError),
    );
  }

  static final ApiClient shared = ApiClient._(
    tokenStorage: TokenStorage.shared,
  );

  factory ApiClient.forTesting({
    required Dio dio,
    required AuthTokenStore tokenStorage,
  }) => ApiClient._(dio: dio, tokenStorage: tokenStorage);

  final Dio dio;
  final AuthTokenStore _tokenStorage;
  FutureOr<void> Function()? _unauthorizedHandler;
  bool _isHandlingUnauthorized = false;

  void setUnauthorizedHandler(FutureOr<void> Function()? handler) {
    _unauthorizedHandler = handler;
  }

  Future<bool> hasAuthToken({ApiBackend backend = ApiBackend.core}) async {
    final token = backend == ApiBackend.partner
        ? await _tokenStorage.readPartnerToken()
        : await _tokenStorage.readToken();
    return token != null && token.isNotEmpty;
  }

  Uri resolveRequestUri(
    String path, {
    Map<String, Object?>? queryParameters,
    ApiBackend backend = ApiBackend.core,
  }) {
    final baseUrl = backend == ApiBackend.core
        ? dio.options.baseUrl
        : _withTrailingSlash(partnerBaseUrl);
    final uri = Uri.parse(baseUrl).resolve(_relativePath(path));
    if (queryParameters == null || queryParameters.isEmpty) return uri;
    return uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        for (final entry in queryParameters.entries)
          entry.key: entry.value?.toString() ?? '',
      },
    );
  }

  Future<Object?> get(
    String path, {
    Map<String, Object?>? queryParameters,
    Object? body,
    bool requiresAuth = true,
    ApiBackend backend = ApiBackend.core,
  }) => _request(
    'GET',
    path,
    queryParameters: queryParameters,
    body: body,
    requiresAuth: requiresAuth,
    backend: backend,
  );

  Future<Object?> post(
    String path, {
    Map<String, Object?>? queryParameters,
    Object? body,
    bool requiresAuth = true,
    ApiBackend backend = ApiBackend.core,
  }) => _request(
    'POST',
    path,
    queryParameters: queryParameters,
    body: body,
    requiresAuth: requiresAuth,
    backend: backend,
  );

  Future<Object?> patch(
    String path, {
    Map<String, Object?>? queryParameters,
    Object? body,
    bool requiresAuth = true,
    ApiBackend backend = ApiBackend.core,
  }) => _request(
    'PATCH',
    path,
    queryParameters: queryParameters,
    body: body,
    requiresAuth: requiresAuth,
    backend: backend,
  );

  Future<Object?> uploadFile(
    String path, {
    required String filePath,
    String fieldName = 'file',
    Map<String, Object?>? queryParameters,
    Map<String, Object?>? body,
    bool requiresAuth = true,
    ApiBackend backend = ApiBackend.core,
  }) async {
    final fields = <String, Object?>{...?body};
    fields[fieldName] = await MultipartFile.fromFile(filePath);
    return _request(
      'POST',
      path,
      queryParameters: queryParameters,
      body: FormData.fromMap(fields),
      requiresAuth: requiresAuth,
      backend: backend,
    );
  }

  Future<Object?> uploadFileBytes(
    String path, {
    required Uint8List bytes,
    required String fileName,
    String fieldName = 'file',
    Map<String, Object?>? queryParameters,
    Map<String, Object?>? body,
    bool requiresAuth = true,
    ApiBackend backend = ApiBackend.core,
  }) {
    final fields = <String, Object?>{...?body};
    fields[fieldName] = MultipartFile.fromBytes(bytes, filename: fileName);
    return _request(
      'POST',
      path,
      queryParameters: queryParameters,
      body: FormData.fromMap(fields),
      requiresAuth: requiresAuth,
      backend: backend,
    );
  }

  Future<Object?> _request(
    String method,
    String path, {
    Map<String, Object?>? queryParameters,
    Object? body,
    required bool requiresAuth,
    required ApiBackend backend,
  }) async {
    try {
      final requestPath = _relativePath(path);
      final response = await dio.request<Object?>(
        backend == ApiBackend.core
            ? requestPath
            : '${_withTrailingSlash(partnerBaseUrl)}$requestPath',
        data: body,
        queryParameters: queryParameters,
        options: Options(
          method: method,
          extra: {'requiresAuth': requiresAuth, 'apiBackend': backend},
        ),
      );
      return response.data;
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['requiresAuth'] == true) {
      final backend = options.extra['apiBackend'] == ApiBackend.partner
          ? ApiBackend.partner
          : ApiBackend.core;
      final token = backend == ApiBackend.partner
          ? await _tokenStorage.readPartnerToken()
          : await _tokenStorage.readToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] =
            '${backend == ApiBackend.partner ? 'Token' : 'Bearer'} $token';
      }
    }
    handler.next(options);
  }

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    if (error.response?.statusCode == 401 &&
        error.requestOptions.extra['requiresAuth'] == true) {
      await _handleUnauthorized();
    }
    handler.next(error);
  }

  Future<void> _handleUnauthorized() async {
    if (_isHandlingUnauthorized) return;
    _isHandlingUnauthorized = true;
    try {
      final handler = _unauthorizedHandler;
      if (handler == null) {
        await _tokenStorage.clear();
      } else {
        await handler();
      }
    } finally {
      _isHandlingUnauthorized = false;
    }
  }

  static ApiException _toApiException(DioException error) {
    final statusCode = error.response?.statusCode;
    final serverMessage = _serverMessage(error.response?.data);
    if (serverMessage != null) {
      return ApiException(
        statusCode: statusCode,
        message: serverMessage,
        originalExceptionType: error.runtimeType.toString(),
        dioExceptionType: error.type.name,
      );
    }

    final message = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'The request timed out. Please try again.',
      DioExceptionType.connectionError =>
        'No internet connection. Check your connection and try again.',
      _ => switch (statusCode) {
        400 => 'The request is invalid. Check the details and try again.',
        401 => 'Your session has expired. Please sign in again.',
        403 => 'You do not have permission to complete this request.',
        404 => 'The requested service could not be found.',
        429 => 'Too many requests. Please wait before trying again.',
        500 => 'The server encountered an error. Please try again later.',
        _ when error.error is SocketException =>
          'No internet connection. Check your connection and try again.',
        _ => 'Something went wrong. Please try again.',
      },
    };
    return ApiException(
      statusCode: statusCode,
      message: message,
      originalExceptionType: error.runtimeType.toString(),
      dioExceptionType: error.type.name,
    );
  }

  static String? _serverMessage(Object? data) {
    if (data is String && data.trim().isNotEmpty) return data.trim();
    if (data is! Map) return null;

    for (final key in ['detail', 'message', 'error', 'non_field_errors']) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
      if (value is List) {
        final messages = value.whereType<String>().toList(growable: false);
        if (messages.isNotEmpty) return messages.join(' ');
      }
    }
    return null;
  }

  static String _relativePath(String path) =>
      path.startsWith('/') ? path.substring(1) : path;

  static String _withTrailingSlash(String baseUrl) =>
      baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
}
