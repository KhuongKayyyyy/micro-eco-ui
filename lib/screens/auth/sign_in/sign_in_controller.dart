import 'dart:developer';

import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/common/utils/auth_guard.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/auth_service.dart';
import 'package:ecommerce_app/data/service/cart_merge_helper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignInController extends GetxController {
  var isLoginEnabled = false.obs;
  final RxBool isLoading = false.obs;
  final RxnString emailError = RxnString();
  final RxnString passwordError = RxnString();
  final AuthService _authService = Get.find<AuthService>();

  late final bool fromGuard;

  // Text field controllers
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fromGuard = isOpenedFromGuard();
    _resetForm();

    _checkValidation();
    emailController.addListener(_checkValidation);
    passwordController.addListener(_checkValidation);
  }

  /// Reset form to initial state
  void _resetForm() {
    isLoginEnabled.value = false;
    emailError.value = null;
    passwordError.value = null;
    emailController.clear();
    passwordController.clear();
  }

  /// Reset form when returning to sign in screen
  void resetFormForNewLogin() {
    _resetForm();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  ///
  /// Check if both email and password fields have content
  ///
  void _checkValidation() {
    final hasEmail = emailController.text.trim().isNotEmpty;
    final hasPassword = passwordController.text.isNotEmpty;
    isLoginEnabled.value = hasEmail && hasPassword;
    if (emailError.value != null) emailError.value = null;
    if (passwordError.value != null) passwordError.value = null;
  }

  ///
  /// Email/Password login
  ///
  Future<void> signInWithEmail() async {
    if (isLoading.value) return;
    final email = emailController.text.trim();
    if (!GetUtils.isEmail(email)) {
      emailError.value = tr('auth.validation.emailInvalid');
      return;
    }
    if (!isLoginEnabled.value) return;

    isLoading.value = true;
    try {
      await CartMergeHelper.runWithMerge(
        () => _authService.login(
          email: email,
          password: passwordController.text,
        ),
      );
      completeAuthFlow(fromGuard: fromGuard);
    } catch (e) {
      final error = AppException.from(e);
      log('Email sign-in failed: ${error.code}');
      emailError.value = error.fieldErrors['email'];
      passwordError.value = error.fieldErrors['password'];
      // Wrong credentials / inactive account: keep the message visible inline.
      if (error.status == 401 || error.status == 403) {
        passwordError.value = error.message;
      }
      SnackBarService.showSnackBar(error.message);
    } finally {
      isLoading.value = false;
    }
  }


  ///
  /// Naver sign-in
  ///
  // Future<void> signInWithGoogle() async {
  //   try {
  //     final responseDTO = await _authService.signInWithGoogle();
  //     _handleSignInResult(responseDTO);
  //   } catch (e) {
  //     log('Google sign-in failed: $e');
  //     SnackBarService.showSnackBar(
  //       '${'signIn.googleLoginFailed'.tr}${e.toString()}',
  //     );
  //   }
  // }

  // ///
  // /// Apple sign-in
  // ///
  // Future<void> signInWithApple() async {
  //   try {
  //     final responseDTO = await _authService.signInWithApple();
  //     _handleSignInResult(responseDTO);
  //   } catch (e) {
  //     log('Apple sign-in failed: $e');
  //     SnackBarService.showSnackBar(
  //       '${'signIn.appleLoginFailed'.tr}${e.toString()}',
  //     );
  //   }
  // }

  // ///
  // /// Naver sign-in
  // ///
  // // Future<void> signInWithNaver() async {
  // //   try {
  // //     final responseDTO = await _authService.signInWithNaver();
  // //     _handleSignInResult(responseDTO);
  // //   } catch (e) {
  // //     log('Naver sign-in failed: $e');
  // //     SnackBarService.showSnackBar('Naver sign-in failed: ${e.toString()}');
  // //   }
  // // }

  // ///
  // /// Kakao sign-in
  // ///
  // Future<void> signInWithKakao() async {
  //   try {
  //     final responseDTO = await _authService.signInWithKakao();
  //     _handleSignInResult(responseDTO);
  //   } catch (e) {
  //     log('Error: $e');
  //     SnackBarService.showSnackBar('${'signIn.error'.tr}${e.toString()}');
  //   }
  // }

  // ///
  // /// Handle sign in result
  // ///
  // Future<void> _handleSignInResult(SignInResponseDTO responseDTO) async {
  //   try {
  //     switch (responseDTO.status) {
  //       // Sign up required
  //       case UserAuthStatus.signUpRequired:
  //         // Save access token
  //         if (responseDTO.accessToken != null) {
  //           await _authService.saveAccessToken(
  //             accessToken: responseDTO.accessToken!.value,
  //           );
  //         }
  //       // todo Navigate to sign up screen

  //       // Banned user
  //       case UserAuthStatus.banned:
  //         EasyLoading.dismiss();
  //         SnackBarService.showSnackBar('signIn.userBanned'.tr);
  //         break;

  //       // Sign up completed status
  //       default:
  //         if (responseDTO.accessToken != null &&
  //             responseDTO.refreshToken != null) {
  //           await _authService.saveToken(
  //             accessToken: responseDTO.accessToken!.value,
  //             refreshToken: responseDTO.refreshToken!.value,
  //           );
  //           EasyLoading.showSuccess('signIn.loginSuccessful'.tr);

  //           // Start badge SSE after successful login
  //           try {
  //             final badgeEventController = Get.find<BadgeEventController>();
  //             badgeEventController.start();
  //           } catch (_) {
  //             // ignore if not available
  //           }
  //         }

  //         // todo Navigate to login completed screen
  //         Get.to(() => TabScreen());
  //     }
  //   } catch (e) {
  //     EasyLoading.dismiss();
  //     SnackBarService.showSnackBar(
  //       '${'signIn.failedToHandleSignIn'.tr}${e.toString()}',
  //     );
  //   }
  // }

  // Future<void> checkStreak() async {
  //   try {
  //     await _authService.checkStreak();
  //     SnackBarService.showSnackBar('signIn.streakChecked'.tr);
  //   } catch (e) {
  //     log('Failed to check streak: ${e.toString()}');
  //     SnackBarService.showSnackBar(
  //       '${'signIn.failedToCheckStreak'.tr}${e.toString()}',
  //     );
  //   }
  // }

  void gotoSignUp() {
    Get.toNamed(AppRoutes.signUp, arguments: {'fromGuard': fromGuard});
  }

  void gotoForgetPassword() {
    Get.toNamed(AppRoutes.forgetPassword);
  }
}
