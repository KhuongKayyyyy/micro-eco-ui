import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/common/utils/form_validators.dart';
import 'package:ecommerce_app/components/dialog/success_dialog.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ResetPasswordScreenController extends GetxController {
  static const int minPasswordLength = FormValidators.minPasswordLength;

  final AuthService _authService = Get.find<AuthService>();

  final RxBool isPassChangeValid = false.obs;
  final RxBool isLoading = false.obs;
  final RxnString passwordError = RxnString();
  final RxnString confirmError = RxnString();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  late final String email;
  late final String otp;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    email = args is Map ? (args['email']?.toString() ?? '') : '';
    otp = args is Map ? (args['otp']?.toString() ?? '') : '';
    newPasswordController.addListener(_onChanged);
    confirmPasswordController.addListener(_onChanged);
  }

  @override
  void onClose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  void _onChanged() {
    isPassChangeValid.value =
        newPasswordController.text.isNotEmpty &&
        confirmPasswordController.text.isNotEmpty;
    if (passwordError.value != null) passwordError.value = null;
    if (confirmError.value != null) confirmError.value = null;
  }

  bool _validate() {
    final password = newPasswordController.text;
    final passwordKey = FormValidators.passwordErrorKey(password);
    passwordError.value = passwordKey == null ? null : tr(passwordKey);
    confirmError.value = confirmPasswordController.text != password
        ? tr('auth.validation.passwordMismatch')
        : null;
    return passwordError.value == null && confirmError.value == null;
  }

  Future<void> onContinue() async {
    if (isLoading.value || !isPassChangeValid.value || !_validate()) return;
    isLoading.value = true;
    try {
      await _authService.resetPassword(
        email: email,
        otp: otp,
        newPassword: newPasswordController.text,
      );
      _showSuccessDialog();
    } catch (e) {
      SnackBarService.showSnackBar(AppException.from(e).message);
    } finally {
      isLoading.value = false;
    }
  }

  void _showSuccessDialog() {
    Get.dialog(
      SucessDialog(
        title: tr('passwordChanged.title'),
        subtitle: tr('passwordChanged.subtitle'),
        buttonText: tr('passwordChanged.login'),
        onButtonTap: () {
          Get.back();
          _goToSignIn();
        },
      ),
      barrierDismissible: false,
    );
  }

  /// Returns to an existing sign-in screen (keeps its guard state) or opens
  /// a new one when the reset flow was started elsewhere.
  void _goToSignIn() {
    var found = false;
    Get.until((route) {
      if (route.settings.name == AppRoutes.signIn) {
        found = true;
        return true;
      }
      return route.settings.name == AppRoutes.tabScreen || route.isFirst;
    });
    if (!found) Get.toNamed(AppRoutes.signIn);
  }
}
