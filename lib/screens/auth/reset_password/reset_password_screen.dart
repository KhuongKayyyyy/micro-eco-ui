import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/auth/auth_widgets.dart';
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/screens/auth/reset_password/reset_password_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ResetPasswordScreen extends BaseScreen<ResetPasswordScreenController> {
  const ResetPasswordScreen({super.key});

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
            context.tr('resetPassword.title'),
            style: context.appText.displaySmall?.copyWith(
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr('resetPassword.subtitle'),
            style: context.appText.bodyLarge?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
          AuthFieldLabel(context.tr('resetPassword.password')),
          Obx(
            () => AuthPasswordField(
              hintText: context.tr('resetPassword.passwordHint'),
              controller: controller.newPasswordController,
              errorText: controller.passwordError.value,
              textInputAction: TextInputAction.next,
              enabled: !controller.isLoading.value,
            ),
          ),
          const SizedBox(height: 16),
          AuthFieldLabel(context.tr('resetPassword.confirmPassword')),
          Obx(
            () => AuthPasswordField(
              hintText: context.tr('resetPassword.confirmPasswordHint'),
              controller: controller.confirmPasswordController,
              errorText: controller.confirmError.value,
              textInputAction: TextInputAction.done,
              enabled: !controller.isLoading.value,
              onSubmitted: (_) => controller.onContinue(),
            ),
          ),
          const SizedBox(height: 32),
          Obx(
            () => AuthSubmitButton(
              text: context.tr('resetPassword.continue'),
              loading: controller.isLoading.value,
              onPressed: controller.isPassChangeValid.value
                  ? controller.onContinue
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
