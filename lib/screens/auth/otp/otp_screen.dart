import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/auth/auth_widgets.dart';
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/screens/auth/otp/otp_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class OtpScreen extends BaseScreen<OtpScreenController> {
  const OtpScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context) {
    final colors = context.appColors;
    return AppBar(
      backgroundColor: colors.surface,
      iconTheme: IconThemeData(color: colors.textPrimary),
    );
  }

  @override
  Widget buildBody(BuildContext context) {
    final colors = context.appColors;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('otp.title'),
            style: context.appText.displaySmall?.copyWith(
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${context.tr('otp.subtitle')} (${controller.email})',
            style: context.appText.bodyLarge?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              for (var i = 0; i < OtpScreenController.codeLength; i++) ...[
                Expanded(child: _OtpBox(controller: controller, index: i)),
                if (i < OtpScreenController.codeLength - 1)
                  const SizedBox(width: 8),
              ],
            ],
          ),
          Obx(() {
            final error = controller.errorText.value;
            if (error == null) return const SizedBox(height: 12);
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                error,
                style: context.appText.bodySmall?.copyWith(
                  color: colors.dangerText,
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          Center(child: _ResendRow(controller: controller)),
          const SizedBox(height: 32),
          Obx(
            () => AuthSubmitButton(
              text: context.tr('otp.verify'),
              loading: controller.isLoading.value,
              onPressed: controller.isCodeFille.value
                  ? controller.verifyOtp
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({required this.controller, required this.index});

  final OtpScreenController controller;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    OutlineInputBorder border(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: AppRadii.smAll,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Semantics(
      label: context.tr('otp.digitLabel', namedArgs: {'index': '${index + 1}'}),
      textField: true,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, event) => controller.onKey(index, event),
        child: TextField(
          controller: controller.otpControllers[index],
          focusNode: controller.otpFocusNodes[index],
          textAlign: TextAlign.center,
          showCursor: false,
          autofillHints: index == 0 ? const [AutofillHints.oneTimeCode] : null,
          style: context.appText.headlineSmall?.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(OtpScreenController.codeLength),
          ],
          decoration: InputDecoration(
            counterText: '',
            filled: true,
            fillColor: colors.surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            enabledBorder: border(colors.border, 1),
            border: border(colors.border, 1),
            focusedBorder: border(colors.accent, 2),
          ),
          onChanged: (value) => controller.onOtpChanged(index, value),
        ),
      ),
    );
  }
}

class _ResendRow extends StatelessWidget {
  const _ResendRow({required this.controller});

  final OtpScreenController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Obx(() {
      final seconds = controller.secondsLeft.value;
      if (seconds > 0) {
        return Text(
          context.tr('otp.resendIn', namedArgs: {'seconds': '$seconds'}),
          style: context.appText.bodyMedium?.copyWith(
            color: colors.textSecondary,
          ),
        );
      }
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            context.tr('otp.emailNotReceived'),
            style: context.appText.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(0, AppSizes.minTouchTarget),
              foregroundColor: colors.accent,
            ),
            onPressed: controller.isResending.value
                ? null
                : controller.resendCode,
            child: Text(
              context.tr('otp.resendCode'),
              style: context.appText.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    });
  }
}
