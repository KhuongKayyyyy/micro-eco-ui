import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/common/utils/form_validators.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/auth/auth_session.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/user_service.dart';
import 'package:ecommerce_app/screens/tab/cart/cart_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// `PATCH users/me/password`. Rules: at least 8 characters with a letter and
/// a digit (same as the backend), different from the current one, confirmed.
/// On success the backend revokes every refresh token and returns no new
/// tokens, so the user is signed out and sent to Sign in.
class ChangePasswordScreenController extends GetxController {
  final currentController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool canSubmit = false.obs;
  final Rx<PasswordStrength> strength = PasswordStrength.empty.obs;
  final RxnString currentError = RxnString();
  final RxnString newError = RxnString();
  final RxnString confirmError = RxnString();

  @override
  void onInit() {
    super.onInit();
    currentController.addListener(_onChanged);
    newController.addListener(_onChanged);
    confirmController.addListener(_onChanged);
  }

  void _onChanged() {
    strength.value = FormValidators.passwordStrength(newController.text);
    canSubmit.value =
        currentController.text.isNotEmpty &&
        newController.text.isNotEmpty &&
        confirmController.text.isNotEmpty;
  }

  void clearError(RxnString error) {
    if (error.value != null) error.value = null;
  }

  bool _validate() {
    final current = currentController.text;
    final next = newController.text;
    currentError.value = current.isEmpty
        ? tr('changePassword.error.currentRequired')
        : null;
    if (!FormValidators.isValidPassword(next)) {
      newError.value = tr('auth.validation.passwordTooShort');
    } else if (next == current) {
      newError.value = tr('changePassword.error.sameAsCurrent');
    } else {
      newError.value = null;
    }
    confirmError.value = confirmController.text != next
        ? tr('auth.validation.passwordMismatch')
        : null;
    return currentError.value == null &&
        newError.value == null &&
        confirmError.value == null;
  }

  Future<void> submit() async {
    if (isLoading.value || !canSubmit.value || !_validate()) return;
    isLoading.value = true;
    try {
      await UserService.changePassword(
        currentPassword: currentController.text,
        newPassword: newController.text,
      );
      await _signOutAfterChange();
    } catch (e) {
      final error = AppException.from(e);
      if (error.message == tr('changePassword.error.wrongCurrent')) {
        currentError.value = error.message;
      } else {
        SnackBarService.showSnackBar(error.message);
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Refresh tokens are revoked: drop the local session, start a guest
  /// session and open Sign in with an explanation.
  Future<void> _signOutAfterChange() async {
    final session = Get.find<AuthSession>();
    await session.clear();
    try {
      await session.ensureSession();
    } catch (_) {
      // Offline: the interceptor requests a guest token on the next call.
    }
    if (Get.isRegistered<CartScreenController>()) {
      Get.find<CartScreenController>().fetchCart();
    }
    // Back to the tab shell, then Sign in on top of it.
    Get.until(
      (route) => route.settings.name == AppRoutes.tabScreen || route.isFirst,
    );
    Get.toNamed(AppRoutes.signIn);
    SnackBarService.showSnackBar(tr('changePassword.successSignIn'));
  }

  @override
  void onClose() {
    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.onClose();
  }
}
