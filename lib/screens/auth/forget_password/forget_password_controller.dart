import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgetPasswordController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final TextEditingController emailController = TextEditingController();
  final RxBool isEmailValid = false.obs;
  final RxBool isLoading = false.obs;
  final RxnString emailError = RxnString();

  @override
  void onInit() {
    super.onInit();
    _checkEmailValidation();
    emailController.addListener(_checkEmailValidation);
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }

  Future<void> sendCode() async {
    if (isLoading.value) return;
    final email = emailController.text.trim();
    if (!GetUtils.isEmail(email)) {
      emailError.value = tr('auth.validation.emailInvalid');
      return;
    }
    isLoading.value = true;
    try {
      // The code is delivered by email; the value echoed by the API is ignored.
      await _authService.forgotPassword(email);
      SnackBarService.showSnackBar(tr('forgetPassword.sendCodeSuccessful'));
      Get.toNamed(AppRoutes.otp, arguments: {'email': email});
    } catch (e) {
      final error = AppException.from(e);
      if (error.status == 404) emailError.value = error.message;
      SnackBarService.showSnackBar(error.message);
    } finally {
      isLoading.value = false;
    }
  }

  void _checkEmailValidation() {
    isEmailValid.value = emailController.text.trim().isNotEmpty;
    if (emailError.value != null) emailError.value = null;
  }
}
