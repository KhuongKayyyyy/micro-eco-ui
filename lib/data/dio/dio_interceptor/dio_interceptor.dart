import 'package:dio/dio.dart';
import 'package:ecommerce_app/common/services/secure_storage_service.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:ecommerce_app/data/auth/auth_session.dart';
import 'package:ecommerce_app/data/dio/error/error_exception_type.dart';
import 'package:get/get.dart';

/// Attaches the gateway bearer token and handles 401 with a single-flight
/// token refresh. Tokens are never logged.
class DioInterceptor extends Interceptor {
  final SecureStorageService storage;

  /// Used to replay the original request after a successful refresh.
  final Dio? dio;

  DioInterceptor({required this.storage, this.dio});

  static const String _retriedKey = 'authRetried';

  AuthSession? get _session =>
      Get.isRegistered<AuthSession>() ? Get.find<AuthSession>() : null;

  bool _isGatewayRequest(RequestOptions options) =>
      options.baseUrl.startsWith(AppEnv.apiBaseUrl);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      if (_isGatewayRequest(options)) {
        final session = _session;
        if (session != null) {
          // The guest/refresh endpoints are public; do not block on them.
          final isAuthEndpoint = options.path.startsWith('api/v1/auth/');
          if (!session.hasToken && !isAuthEndpoint) {
            await session.ensureSession();
          }
          final token = session.accessToken;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
      } else {
        // Legacy behaviour for non-gateway services.
        if (options.extra['requiresAccessToken'] == true) {
          final accessToken = await storage.get(SecureStorageKey.accessToken);
          options.headers['authorization'] = 'Bearer $accessToken';
        }
        if (options.extra['requiresRefreshToken'] == true) {
          final refreshToken = await storage.get(SecureStorageKey.refreshToken);
          options.headers['refreshToken'] = refreshToken;
        }
      }
      handler.next(options);
    } catch (e) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: TokenMissingException(
            'Access token or refresh token is missing',
          ),
          type: DioExceptionType.unknown,
        ),
      );
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final session = _session;

    final shouldHandle = err.response?.statusCode == 401 &&
        session != null &&
        _isGatewayRequest(options) &&
        !options.path.startsWith('api/v1/auth/') &&
        options.extra[_retriedKey] != true;

    if (!shouldHandle) {
      return handler.next(err);
    }

    final sentHeader = options.headers['Authorization']?.toString();
    final currentHeader = session.accessToken == null
        ? null
        : 'Bearer ${session.accessToken}';

    // Another request already rotated the token: just replay with the new one.
    var canRetry = sentHeader != null &&
        currentHeader != null &&
        sentHeader != currentHeader;

    if (!canRetry && session.isLoggedIn) {
      canRetry = await session.refreshTokens();
    }

    if (canRetry) {
      try {
        options.headers['Authorization'] = 'Bearer ${session.accessToken}';
        options.extra[_retriedKey] = true;
        final response = await (dio ?? Dio()).fetch<dynamic>(options);
        return handler.resolve(response);
      } on DioException catch (retryError) {
        return handler.next(retryError);
      }
    }

    // Refresh failed or the session is a guest session.
    await session.expireSession();
    handler.next(err);
  }
}
