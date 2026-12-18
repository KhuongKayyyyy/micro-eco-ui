import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/common/utils/form_validators.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/user_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// `PATCH users/me/password`. The backend only checks that both fields are
/// non-blank and that the current password matches; length, "new differs
/// from current" and confirmation are checked here.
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
    if (next.length < FormValidators.minPasswordLength) {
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
      Get.back();
      SnackBarService.showSnackBar(tr('changePassword.success'));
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

  @override
  void onClose() {
    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.onClose();
  }
}
