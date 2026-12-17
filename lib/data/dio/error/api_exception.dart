import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';

/// Application-level error built from a [DioException] and the backend error
/// envelope (`ApiResponse.error` = `ApiError {code, message, status, path,
/// details, fieldErrors}`).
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

  final String code;
  final String message;
  final int? status;
  final List<String> details;
  final Map<String, String> fieldErrors;
  final String? serverMessage;

  bool get isNetwork => code == codeNetwork || code == codeTimeout;
  bool get isUnauthorized => status == 401;
  bool get isForbidden => status == 403;
  bool get isNotFound => status == 404;
  bool get isInsufficientStock => code == codeInsufficientStock;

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
        return AppException._fromResponse(error.response);
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
      default:
        if (inner != null && inner.toString().contains('SocketException')) {
          return AppException(code: codeNetwork, message: tr('error.network'));
        }
        return AppException(code: codeUnknown, message: tr('error.unknown'));
    }
  }

  factory AppException._fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode;
    final data = response?.data;

    var code = '';
    String? serverMessage;
    var details = <String>[];
    var fieldErrors = <String, String>{};

    if (data is Map) {
      // Envelope: {success:false, error:{...}}; also accept a bare ApiError.
      final rawError = data['error'];
      final source = rawError is Map ? rawError : data;
      code = source['code']?.toString().trim() ?? '';
      serverMessage = source['message']?.toString();
      final rawDetails = source['details'];
      if (rawDetails is List) {
        details = rawDetails.map((e) => e.toString()).toList();
      }
      final rawFields = source['fieldErrors'];
      if (rawFields is Map) {
        fieldErrors = rawFields.map(
          (key, value) => MapEntry(key.toString(), value.toString()),
        );
      }
    }

    // A bare 409 without an error code is treated as a stock conflict.
    if (status == 409 && code.isEmpty) code = codeInsufficientStock;

    return AppException(
      code: code.isEmpty ? 'HTTP_${status ?? 0}' : code,
      message: _localizedMessage(status: status, code: code),
      status: status,
      details: details,
      fieldErrors: fieldErrors,
      serverMessage: serverMessage,
    );
  }

  static String _localizedMessage({int? status, required String code}) {
    final upperCode = code.toUpperCase();
    if (upperCode == codeInsufficientStock || upperCode.contains('STOCK')) {
      return tr('error.insufficientStock');
    }
    switch (status) {
      case 400:
      case 422:
        return tr('error.validation');
      case 401:
        return tr('error.unauthorized');
      case 403:
        return tr('error.forbidden');
      case 404:
        return tr('error.notFound');
      case 408:
        return tr('error.timeout');
      case 409:
        return tr('error.unknown');
    }
    if (status != null && status >= 500) return tr('error.server');
    return tr('error.unknown');
  }

  @override
  String toString() => message;
}
