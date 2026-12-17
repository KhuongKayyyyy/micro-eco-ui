import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppEnv {
  static const String _defaultProductServiceBaseUrl = 'http://localhost:8080/';
  static const String _defaultApiBaseUrl = 'http://localhost:8000/';

  /// API gateway base URL from `.env` (`API_GATEWAY_BASE_URL`). Every backend
  /// call goes through it. Always ends with '/'.
  static String get apiBaseUrl {
    final raw = dotenv.env['API_GATEWAY_BASE_URL']?.trim();
    if (raw == null || raw.isEmpty) return _defaultApiBaseUrl;
    return raw.endsWith('/') ? raw : '$raw/';
  }

  /// Product-category microservice base URL from `.env`.
  /// Fallback: [ _defaultProductServiceBaseUrl ].
  static String get productServiceBaseUrl {
    final raw = dotenv.env['PRODUCT_SERVICE_BASE_URL']?.trim();
    if (raw == null || raw.isEmpty) return _defaultProductServiceBaseUrl;
    return raw.endsWith('/') ? raw : '$raw/';
  }
}
