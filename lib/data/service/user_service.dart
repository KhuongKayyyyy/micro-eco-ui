import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/constants/api_path.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:ecommerce_app/data/dio/dio_service.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/model/auth/user_profile_model.dart';
import 'package:get/get.dart';

/// Profile calls of the signed-in user (`users/me`). Each successful write
/// returns the updated profile so callers can refresh the Account header.
class UserService {
  static DioService get _dio => Get.find<DioService>();

  /// `GET users/me`.
  static Future<UserProfileModel> getMe() async {
    final data = await _dio.get<dynamic>(
      path: ApiPath.userMe,
      baseUrl: AppEnv.apiBaseUrl,
    );
    return _profile(data);
  }

  /// `PUT users/me`. Email is not sent, so it never changes here.
  static Future<UserProfileModel> updateMe({
    required String fullName,
    required String phone,
  }) async {
    final data = await _dio.put<dynamic>(
      path: ApiPath.userMe,
      data: {'fullName': fullName.trim(), 'phone': phone.trim()},
      baseUrl: AppEnv.apiBaseUrl,
    );
    return _profile(data);
  }

  /// `PATCH users/me/avatar`. The URL must be http(s).
  static Future<UserProfileModel> updateAvatar(String url) async {
    final data = await _dio.patch<dynamic>(
      path: ApiPath.userMeAvatar,
      data: {'avatarUrl': url.trim()},
      baseUrl: AppEnv.apiBaseUrl,
    );
    return _profile(data);
  }

  /// `DELETE users/me/avatar` (204), then reloads the profile.
  static Future<UserProfileModel> removeAvatar() async {
    await _dio.delete<dynamic>(
      path: ApiPath.userMeAvatar,
      baseUrl: AppEnv.apiBaseUrl,
    );
    return getMe();
  }

  /// `PATCH users/me/password` (204, no tokens). The new password needs at
  /// least 8 characters with a letter and a digit. On success the backend
  /// revokes every refresh token, so callers sign the user out. A wrong
  /// current password is a 400 "Current password is invalid"; it is mapped
  /// to `changePassword.error.wrongCurrent`.
  static Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _dio.patch<dynamic>(
        path: ApiPath.userMePassword,
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
        baseUrl: AppEnv.apiBaseUrl,
      );
    } catch (e) {
      final error = AppException.from(e);
      final text = (error.serverMessage ?? '').toLowerCase();
      if (error.status == 400 && text.contains('current password')) {
        throw AppException(
          code: error.code,
          message: tr('changePassword.error.wrongCurrent'),
          status: error.status,
          details: error.details,
          fieldErrors: error.fieldErrors,
          serverMessage: error.serverMessage,
        );
      }
      throw error;
    }
  }

  static UserProfileModel _profile(dynamic data) {
    if (data is! Map) throw AppException.from(StateError('Invalid profile'));
    return UserProfileModel.fromJson(Map<String, dynamic>.from(data));
  }
}
