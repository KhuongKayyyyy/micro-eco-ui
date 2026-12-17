import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class OtpScreenController extends GetxController {
  static const int codeLength = 6;
  static const int resendSeconds = 60;

  final AuthService _authService = Get.find<AuthService>();

  final RxBool isCodeFille = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool isResending = false.obs;
  final RxInt secondsLeft = resendSeconds.obs;
  final RxnString errorText = RxnString();
  late final String email;

  final List<TextEditingController> otpControllers = List.generate(
    codeLength,
    (_) => TextEditingController(),
  );
  final List<FocusNode> otpFocusNodes = List.generate(
    codeLength,
    (_) => FocusNode(),
  );

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    email = args is Map ? (args['email']?.toString() ?? '') : '';
    for (final controller in otpControllers) {
      controller.addListener(_checkOtpFilled);
    }
    _startCountdown();
  }

  String get otpCode =>
      otpControllers.map((controller) => controller.text).join();

  bool get canResend => secondsLeft.value == 0 && !isResending.value;

  /// Handles typing, deleting and pasting. A multi-digit value is spread over
  /// the boxes (a full 6 digit paste always starts at the first box).
  void onOtpChanged(int index, String value) {
    errorText.value = null;
    final digits = value.replaceAll(RegExp(r'\D'), '');

    if (digits.isEmpty) {
      otpControllers[index].clear();
      if (index > 0) otpFocusNodes[index - 1].requestFocus();
      return;
    }

    if (digits.length == 1) {
      otpControllers[index].text = digits;
      if (index < codeLength - 1) otpFocusNodes[index + 1].requestFocus();
      return;
    }

    final start = digits.length >= codeLength ? 0 : index;
    var last = start;
    for (var i = 0; i < digits.length && start + i < codeLength; i++) {
      last = start + i;
      otpControllers[last].text = digits[i];
    }
    final next = last < codeLength - 1 ? last + 1 : last;
    otpFocusNodes[next].requestFocus();
  }

  /// Backspace on an empty box moves to the previous box and clears it.
  KeyEventResult onKey(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        otpControllers[index].text.isEmpty &&
        index > 0) {
      otpControllers[index - 1].clear();
      otpFocusNodes[index - 1].requestFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _checkOtpFilled() {
    isCodeFille.value = otpCode.length == codeLength;
  }

  void _startCountdown() {
    _timer?.cancel();
    secondsLeft.value = resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsLeft.value <= 1) {
        secondsLeft.value = 0;
        timer.cancel();
      } else {
        secondsLeft.value--;
      }
    });
  }

  Future<void> resendCode() async {
    if (!canResend) return;
    isResending.value = true;
    try {
      // The code is delivered by email; the value echoed by the API is ignored.
      await _authService.forgotPassword(email);
      for (final controller in otpControllers) {
        controller.clear();
      }
      errorText.value = null;
      otpFocusNodes.first.requestFocus();
      _startCountdown();
      SnackBarService.showSnackBar(tr('otp.resent'));
    } catch (e) {
      SnackBarService.showSnackBar(AppException.from(e).message);
    } finally {
      isResending.value = false;
    }
  }

  Future<void> verifyOtp() async {
    if (isLoading.value) return;
    final code = otpCode;
    if (code.length != codeLength) {
      errorText.value = tr('auth.validation.otpIncomplete');
      return;
    }
    isLoading.value = true;
    try {
      await _authService.verifyOtp(email: email, otp: code);
      Get.toNamed(
        AppRoutes.resetPassword,
        arguments: {'email': email, 'otp': code},
      );
    } catch (e) {
      final error = AppException.from(e);
      errorText.value = error.message;
      SnackBarService.showSnackBar(error.message);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    for (final controller in otpControllers) {
      controller.dispose();
    }
    for (final node in otpFocusNodes) {
      node.dispose();
    }
    super.onClose();
  }
}
