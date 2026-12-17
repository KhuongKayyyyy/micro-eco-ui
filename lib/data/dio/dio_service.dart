import 'package:dio/dio.dart';
import 'package:ecommerce_app/common/services/secure_storage_service.dart';
import 'package:ecommerce_app/data/dio/dio_interceptor/dio_interceptor.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/dio/error/error_exception_type.dart';
import 'package:flutter/foundation.dart';

/// Token type (decides whether a token header is added)
enum TokenType { none, access, refresh, both }

/// Base URL
abstract class BaseURL {
  static const String dev = "http://34.47.125.196:3000/";
  static const String prod = "https://api.studychingu.com/";
  static const String address = "https://provinces.open-api.vn/api/v2";
}

/// Network service
class DioService {
  static final DioService _instance = DioService._internal();
  factory DioService() => _instance;

  late final Dio _dio;
  final SecureStorageService _storage = SecureStorageService();

  /// When [baseUrl] is null or blank, requests use [BaseURL.dev].
  String _effectiveBaseUrl(String? baseUrl) {
    final t = baseUrl?.trim() ?? '';
    return t.isEmpty ? BaseURL.dev : t;
  }

  BaseOptions _baseOptionsForRequest(String? baseUrl) {
    return _dio.options.copyWith(baseUrl: _effectiveBaseUrl(baseUrl));
  }

  /// Applies HTTP method, merges token [Options], then [fetch] with a per-request base URL.
  Future<T> _request<T>({
    required String method,
    required String path,
    String? baseUrl,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    TokenType tokenType = TokenType.none,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
  }) async {
    final merged = _mergeOptionsWithTokenType(
      options: options,
      tokenType: tokenType,
    );
    final methodOpts = merged ?? Options();
    methodOpts.method = method;

    final requestOptions = methodOpts.compose(
      _baseOptionsForRequest(baseUrl),
      path,
      data: data,
      queryParameters: queryParameters,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
      cancelToken: cancelToken,
    );

    final response = await _dio.fetch<T>(requestOptions);
    return response.data as T;
  }

  // Constructor (instances cannot be created from outside)
  DioService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: BaseURL.dev,
        connectTimeout: const Duration(seconds: 45),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Accept': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      // Logs only in debug builds; auth bodies (passwords, OTPs, tokens) are never logged.
      _SafeLogInterceptor(),
    );

    // Token interceptor
    _dio.interceptors.add(DioInterceptor(storage: _storage, dio: _dio));
  }

  // GET request
  Future<T> get<T>({
    required String path,
    Map<String, dynamic>? parameters,
    Options? options,
    TokenType tokenType = TokenType.none,

    /// Omit or leave empty to use [BaseURL.dev].
    String? baseUrl,
  }) async {
    try {
      return await _request<T>(
        method: 'GET',
        path: path,
        baseUrl: baseUrl,
        queryParameters: parameters,
        options: options,
        tokenType: tokenType,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // POST request
  Future<T> post<T>({
    required String path,
    dynamic data,
    Map<String, dynamic>? parameters,
    Options? options,
    TokenType tokenType = TokenType.none,
    ProgressCallback? onReceiveProgress,
    ProgressCallback? onSendProgress,

    /// Omit or leave empty to use [BaseURL.dev].
    String? baseUrl,
  }) async {
    try {
      return await _request<T>(
        method: 'POST',
        path: path,
        baseUrl: baseUrl,
        data: data,
        queryParameters: parameters,
        options: options,
        tokenType: tokenType,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// PUT request
  Future<T> put<T>({
    required String path,
    dynamic data,
    Map<String, dynamic>? parameters,
    Options? options,
    TokenType tokenType = TokenType.none,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,

    /// Omit or leave empty to use [BaseURL.dev].
    String? baseUrl,
  }) async {
    try {
      return await _request<T>(
        method: 'PUT',
        path: path,
        baseUrl: baseUrl,
        data: data,
        queryParameters: parameters,
        options: options,
        tokenType: tokenType,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// PATCH request
  Future<T> patch<T>({
    required String path,
    dynamic data,
    Map<String, dynamic>? parameters,
    Options? options,
    TokenType tokenType = TokenType.none,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,

    /// Omit or leave empty to use [BaseURL.dev].
    String? baseUrl,
  }) async {
    try {
      return await _request<T>(
        method: 'PATCH',
        path: path,
        baseUrl: baseUrl,
        data: data,
        queryParameters: parameters,
        options: options,
        tokenType: tokenType,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// DELETE request
  Future<T> delete<T>({
    required String path,
    dynamic data,
    Map<String, dynamic>? parameters,
    Options? options,
    TokenType tokenType = TokenType.none,

    /// Omit or leave empty to use [BaseURL.dev].
    String? baseUrl,
  }) async {
    try {
      return await _request<T>(
        method: 'DELETE',
        path: path,
        baseUrl: baseUrl,
        data: data,
        queryParameters: parameters,
        options: options,
        tokenType: tokenType,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// File download
  Future<void> download({
    required String url,
    required String savePath,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      await _dio.download(
        url,
        savePath,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  ///
  /// Add options depending on the token type
  ///
  Options? _mergeOptionsWithTokenType({
    Options? options,
    required TokenType tokenType,
  }) {
    // Create new options if none are given
    final extra = Map<String, dynamic>.from(options?.extra ?? {});

    switch (tokenType) {
      case TokenType.access:
        extra['requiresAccessToken'] = true;
        break;
      case TokenType.refresh:
        extra['requiresRefreshToken'] = true;
        break;
      case TokenType.both:
        extra['requiresAccessToken'] = true;
        extra['requiresRefreshToken'] = true;
        break;
      case TokenType.none:
        return options;
    }

    return Options(
      method: options?.method,
      sendTimeout: options?.sendTimeout,
      receiveTimeout: options?.receiveTimeout,
      extra: extra,
      headers: options?.headers,
      responseType: options?.responseType,
      contentType: options?.contentType,
      validateStatus: options?.validateStatus,
      receiveDataWhenStatusError: options?.receiveDataWhenStatusError,
      followRedirects: options?.followRedirects,
      maxRedirects: options?.maxRedirects,
      requestEncoder: options?.requestEncoder,
      responseDecoder: options?.responseDecoder,
    );
  }

  // Error handling: always converts to a localized AppException
  Exception _handleError(DioException error) {
    if (error.error is TokenMissingException) {
      return error.error as TokenMissingException;
    }
    return AppException.fromDio(error);
  }
}

/// Debug-only request/response logger that never prints auth payloads or
/// headers. Bodies of `api/v1/auth/*` calls are replaced by a placeholder and
/// long bodies are truncated.
class _SafeLogInterceptor extends Interceptor {
  static const int _maxBodyLength = 800;

  bool _isSensitive(RequestOptions options) =>
      options.path.contains('api/v1/auth/') ||
      options.path.contains('users/me/password');

  String _body(RequestOptions options, Object? data) {
    if (_isSensitive(options)) return '<redacted>';
    final text = data?.toString() ?? '';
    return text.length > _maxBodyLength
        ? '${text.substring(0, _maxBodyLength)}...'
        : text;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('--> ${options.method} ${options.uri}');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      final options = response.requestOptions;
      debugPrint('<-- ${response.statusCode} ${options.uri} '
          '${_body(options, response.data)}');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      final options = err.requestOptions;
      debugPrint('<-- ERR ${err.response?.statusCode ?? '-'} ${options.uri} '
          '${_body(options, err.response?.data)}');
    }
    handler.next(err);
  }
}
