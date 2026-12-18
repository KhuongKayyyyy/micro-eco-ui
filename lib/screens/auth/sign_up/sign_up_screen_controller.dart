import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/common/utils/auth_guard.dart';
import 'package:ecommerce_app/common/utils/form_validators.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/auth_service.dart';
import 'package:ecommerce_app/data/service/cart_merge_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

export 'package:ecommerce_app/common/utils/form_validators.dart'
    show PasswordStrength;

class SignUpScreenController extends GetxController {
  static const int minPasswordLength = FormValidators.minPasswordLength;

  final AuthService _authService = Get.find<AuthService>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool acceptTerms = false.obs;
  final RxBool termsError = false.obs;
  final Rx<PasswordStrength> strength = PasswordStrength.empty.obs;

  final RxnString nameError = RxnString();
  final RxnString emailError = RxnString();
  final RxnString phoneError = RxnString();
  final RxnString passwordError = RxnString();
  final RxnString confirmError = RxnString();

  late final bool fromGuard;

  @override
  void onInit() {
    super.onInit();
    fromGuard = isOpenedFromGuard();
    passwordController.addListener(_updateStrength);
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.onClose();
  }

  void toggleTerms(bool? value) {
    acceptTerms.value = value ?? false;
    if (acceptTerms.value) termsError.value = false;
  }

  void clearError(RxnString error) {
    if (error.value != null) error.value = null;
  }

  void _updateStrength() {
    strength.value = FormValidators.passwordStrength(passwordController.text);
  }

  String get _normalizedPhone =>
      FormValidators.normalizePhone(phoneController.text);

  bool _validate() {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = _normalizedPhone;
    final password = passwordController.text;

    nameError.value = name.isEmpty ? tr('auth.validation.nameRequired') : null;
    emailError.value = email.isEmpty
        ? tr('auth.validation.emailRequired')
        : (GetUtils.isEmail(email) ? null : tr('auth.validation.emailInvalid'));
    phoneError.value = phone.isEmpty
        ? tr('auth.validation.phoneRequired')
        : (FormValidators.vnPhonePattern.hasMatch(phone)
              ? null
              : tr('auth.validation.phoneInvalid'));
    passwordError.value = password.isEmpty
        ? tr('auth.validation.passwordRequired')
        : (password.length < minPasswordLength
              ? tr('auth.validation.passwordTooShort')
              : null);
    confirmError.value = confirmController.text != password
        ? tr('auth.validation.passwordMismatch')
        : null;
    termsError.value = !acceptTerms.value;

    return nameError.value == null &&
        emailError.value == null &&
        phoneError.value == null &&
        passwordError.value == null &&
        confirmError.value == null &&
        !termsError.value;
  }

  Future<void> submit() async {
    if (isLoading.value || !_validate()) return;
    isLoading.value = true;
    try {
      await CartMergeHelper.runWithMerge(
        () => _authService.register(
          fullName: nameController.text,
          email: emailController.text,
          phone: _normalizedPhone,
          password: passwordController.text,
        ),
      );
      SnackBarService.showSnackBar(tr('auth.signUp.success'));
      completeAuthFlow(fromGuard: fromGuard);
    } catch (e) {
      final error = AppException.from(e);
      nameError.value = error.fieldErrors['fullName'];
      emailError.value = error.fieldErrors['email'];
      phoneError.value = error.fieldErrors['phone'];
      passwordError.value = error.fieldErrors['password'];
      if (error.status == 409) emailError.value = error.message;
      SnackBarService.showSnackBar(error.message);
    } finally {
      isLoading.value = false;
    }
  }

  void goToSignIn() => Get.back();
}
