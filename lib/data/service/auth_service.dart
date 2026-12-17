import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/constants/api_path.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:ecommerce_app/data/auth/auth_session.dart';
import 'package:ecommerce_app/data/dio/dio_service.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/model/auth/auth_response.dart';
import 'package:ecommerce_app/model/auth/user_profile_model.dart';
import 'package:get/get.dart';

/// Authentication API calls. Backend failures are rethrown as
/// [AppException] with a localized, action-oriented message.
class AuthService {
  DioService get _dio => Get.find<DioService>();
  AuthSession get _session => Get.find<AuthSession>();

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final data = await _guard(
      () => _dio.post<dynamic>(
        path: ApiPath.authLogin,
        data: {'email': email.trim(), 'password': password},
        baseUrl: AppEnv.apiBaseUrl,
      ),
      _loginError,
    );
    return _saveAuth(data);
  }

  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final data = await _guard(
      () => _dio.post<dynamic>(
        path: ApiPath.authRegister,
        data: {
          'fullName': fullName.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
          'password': password,
        },
        baseUrl: AppEnv.apiBaseUrl,
      ),
      _registerError,
    );
    return _saveAuth(data);
  }

  /// Revokes the refresh token on the server. Failures are ignored because
  /// the local session is cleared either way.
  Future<void> logout() async {
    final token = _session.refreshToken;
    if (token == null || token.isEmpty) return;
    try {
      await _dio.post<dynamic>(
        path: ApiPath.authLogout,
        data: {'refreshToken': token},
        baseUrl: AppEnv.apiBaseUrl,
      );
    } catch (_) {
      // Ignored on purpose.
    }
  }

  /// Requests a reset code by email. The backend echoes the code in its
  /// response; it is deliberately not read here.
  Future<void> forgotPassword(String email) async {
    await _guard(
      () => _dio.post<dynamic>(
        path: ApiPath.authForgotPassword,
        data: {'email': email.trim()},
        baseUrl: AppEnv.apiBaseUrl,
      ),
      _otpError,
    );
  }

  Future<void> verifyOtp({required String email, required String otp}) async {
    await _guard(
      () => _dio.post<dynamic>(
        path: ApiPath.authVerifyOtp,
        data: {'email': email.trim(), 'otp': otp},
        baseUrl: AppEnv.apiBaseUrl,
      ),
      _otpError,
    );
  }

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    await _guard(
      () => _dio.post<dynamic>(
        path: ApiPath.authResetPassword,
        data: {
          'email': email.trim(),
          'otp': otp,
          'newPassword': newPassword,
        },
        baseUrl: AppEnv.apiBaseUrl,
      ),
      _otpError,
    );
  }

  Future<UserProfileModel> getMe() async {
    final data = await _guard(
      () => _dio.get<dynamic>(path: ApiPath.userMe, baseUrl: AppEnv.apiBaseUrl),
      (e) => e,
    );
    if (data is! Map) throw AppException.from(StateError('Invalid profile'));
    return UserProfileModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<AuthResponse> _saveAuth(dynamic data) async {
    if (data is! Map) throw AppException.from(StateError('Invalid auth'));
    final response = AuthResponse.fromJson(Map<String, dynamic>.from(data));
    await _session.saveAuth(response.raw);
    return response;
  }

  Future<T> _guard<T>(
    Future<T> Function() call,
    AppException Function(AppException) map,
  ) async {
    try {
      return await call();
    } catch (e) {
      throw map(AppException.from(e));
    }
  }

  AppException _copy(AppException e, String key) {
    return AppException(
      code: e.code,
      message: tr(key),
      status: e.status,
      details: e.details,
      fieldErrors: e.fieldErrors,
      serverMessage: e.serverMessage,
    );
  }

  AppException _loginError(AppException e) {
    if (e.status != 401) return e;
    final text = (e.serverMessage ?? '').toLowerCase();
    return _copy(
      e,
      text.contains('not active')
          ? 'auth.error.accountInactive'
          : 'auth.error.invalidCredentials',
    );
  }

  AppException _registerError(AppException e) {
    if (e.status == 409) return _copy(e, 'auth.error.emailExists');
    return e;
  }

  /// Shared by forgot-password, verify-otp and reset-password. The backend
  /// uses the same code for wrong and expired OTPs, so the text decides.
  AppException _otpError(AppException e) {
    if (e.status == 404) return _copy(e, 'auth.error.emailNotFound');
    if (e.status == 400) {
      final text = (e.serverMessage ?? '').toLowerCase();
      if (text.contains('expired')) return _copy(e, 'auth.error.otpExpired');
      if (text.contains('otp')) return _copy(e, 'auth.error.otpInvalid');
    }
    return e;
  }
}
