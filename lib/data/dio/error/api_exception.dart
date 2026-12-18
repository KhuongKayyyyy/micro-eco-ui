import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';

/// One entry of the 409 `INSUFFICIENT_RESOURCE` details list
/// (`{sku, requested, available}`) sent by orderService checkout.
class StockShortage {
  const StockShortage({
    required this.sku,
    required this.requested,
    required this.available,
  });

  final String sku;
  final int requested;
  final int available;

  static int _int(dynamic v) =>
      v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;

  /// Returns null when [raw] is not a shortage object (e.g. a plain string).
  static StockShortage? tryParse(dynamic raw) {
    if (raw is! Map) return null;
    final sku = raw['sku']?.toString().trim() ?? '';
    if (sku.isEmpty) return null;
    return StockShortage(
      sku: sku,
      requested: _int(raw['requested']),
      available: _int(raw['available']),
    );
  }
}

/// Parsed backend error envelope (`ApiResponse.error` = `ApiError {code,
/// message, status, path, details, fieldErrors}`). Pure Dart, no
/// localization, so it can be unit tested.
class ApiErrorBody {
  const ApiErrorBody({
    this.code = '',
    this.message,
    this.details = const [],
    this.fieldErrors = const {},
  });

  final String code;
  final String? message;

  /// Raw details: strings or objects (e.g. stock shortages).
  final List<Object?> details;
  final Map<String, String> fieldErrors;

  /// Accepts `{success:false, error:{...}}` or a bare ApiError map.
  factory ApiErrorBody.parse(dynamic data) {
    if (data is! Map) return const ApiErrorBody();
    final rawError = data['error'];
    final source = rawError is Map ? rawError : data;
    final rawDetails = source['details'];
    final rawFields = source['fieldErrors'];
    return ApiErrorBody(
      code: source['code']?.toString().trim() ?? '',
      message: source['message']?.toString(),
      details: rawDetails is List ? List<Object?>.from(rawDetails) : const [],
      fieldErrors: rawFields is Map
          ? rawFields.map(
              (key, value) => MapEntry(key.toString(), value.toString()),
            )
          : const {},
    );
  }
}

/// Application-level error built from a [DioException] and the backend error
/// envelope.
///
/// [message] is always a localized, user-presentable text. The raw backend
/// text (English, for logs/diagnostics) is kept in [serverMessage].
class AppException implements Exception {
  AppException({
    required this.code,
    required this.message,
    this.status,
    this.details = const [],
    this.fieldErrors = const {},
    this.serverMessage,
  });

  static const String codeNetwork = 'NETWORK_ERROR';
  static const String codeTimeout = 'TIMEOUT';
  static const String codeCancelled = 'CANCELLED';
  static const String codeUnknown = 'UNKNOWN';
  static const String codeInsufficientStock = 'INSUFFICIENT_STOCK';

  /// Backend codes (shared `ApplicationException` subclasses).
  static const String codeInsufficientResource = 'INSUFFICIENT_RESOURCE';
  static const String codeCartLocked = 'CART_LOCKED';
  static const String codeInvalidOrderState = 'INVALID_ORDER_STATE';
  static const String codeConflict = 'CONFLICT';
  static const String codeValidation = 'VALIDATION_ERROR';
  static const String codeNotFound = 'NOT_FOUND';

  final String code;
  final String message;
  final int? status;

  /// Raw `details` of the error envelope: strings or objects.
  final List<Object?> details;
  final Map<String, String> fieldErrors;
  final String? serverMessage;

  bool get isNetwork => code == codeNetwork || code == codeTimeout;
  bool get isUnauthorized => status == 401;
  bool get isForbidden => status == 403;
  bool get isNotFound => status == 404;
  bool get isConflict => status == 409;
  bool get isInsufficientStock =>
      code == codeInsufficientStock || code == codeInsufficientResource;
  bool get isCartLocked => code == codeCartLocked;
  bool get isInvalidOrderState => code == codeInvalidOrderState;

  /// Structured stock shortages from `details` (empty when none).
  List<StockShortage> get stockShortages => details
      .map(StockShortage.tryParse)
      .whereType<StockShortage>()
      .toList();

  /// Converts any thrown object into an [AppException].
  static AppException from(Object error) {
    if (error is AppException) return error;
    if (error is DioException) return AppException.fromDio(error);
    return AppException(code: codeUnknown, message: tr('error.unknown'));
  }

  factory AppException.fromDio(DioException error) {
    final inner = error.error;
    if (inner is AppException) return inner;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppException(code: codeTimeout, message: tr('error.timeout'));
      case DioExceptionType.connectionError:
        return AppException(code: codeNetwork, message: tr('error.network'));
      case DioExceptionType.cancel:
        return AppException(code: codeCancelled, message: tr('error.unknown'));
      case DioExceptionType.badResponse:
        return AppException.fromResponse(
          status: error.response?.statusCode,
          data: error.response?.data,
        );
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
      default:
        if (inner != null && inner.toString().contains('SocketException')) {
          return AppException(code: codeNetwork, message: tr('error.network'));
        }
        return AppException(code: codeUnknown, message: tr('error.unknown'));
    }
  }

  /// Builds the exception from an HTTP status and response body.
  factory AppException.fromResponse({int? status, dynamic data}) {
    final body = ApiErrorBody.parse(data);
    var code = body.code;
    // A bare 409 without an error code is treated as a stock conflict.
    if (status == 409 && code.isEmpty) code = codeInsufficientStock;

    return AppException(
      code: code.isEmpty ? 'HTTP_${status ?? 0}' : code,
      message: tr(messageKeyFor(status: status, code: code)),
      status: status,
      details: body.details,
      fieldErrors: body.fieldErrors,
      serverMessage: body.message,
    );
  }

  /// Translation key of the user message for a status / backend code.
  static String messageKeyFor({int? status, required String code}) {
    final upperCode = code.toUpperCase();
    if (upperCode == codeInsufficientStock ||
        upperCode == codeInsufficientResource ||
        upperCode.contains('STOCK')) {
      return 'error.insufficientStock';
    }
    if (upperCode == codeCartLocked) return 'error.cartLocked';
    if (upperCode == codeInvalidOrderState) return 'error.invalidOrderState';
    switch (status) {
      case 400:
      case 422:
        return 'error.validation';
      case 401:
        return 'error.unauthorized';
      case 403:
        return 'error.forbidden';
      case 404:
        return 'error.notFound';
      case 408:
        return 'error.timeout';
      case 409:
        return 'error.conflict';
    }
    if (status != null && status >= 500) return 'error.server';
    return 'error.unknown';
  }

  @override
  String toString() => message;
}
