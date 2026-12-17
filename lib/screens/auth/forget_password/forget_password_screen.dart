import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/auth/auth_widgets.dart';
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/components/general/app_textfield.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/screens/auth/forget_password/forget_password_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgetPasswordScreen extends BaseScreen<ForgetPasswordController> {
  const ForgetPasswordScreen({super.key});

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
            context.tr('forgetPassword.title'),
            style: context.appText.displaySmall?.copyWith(
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.tr('forgetPassword.subtitle'),
            style: context.appText.bodyLarge?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
          AuthFieldLabel(context.tr('signIn.email')),
          Obx(
            () => AppTextField(
              textController: controller.emailController,
              hintText: context.tr('signIn.emailHint'),
              keyBoardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              errorText: controller.emailError.value,
              enabled: !controller.isLoading.value,
              onSubmmited: (_) => controller.sendCode(),
            ),
          ),
          const SizedBox(height: 24),
          Obx(
            () => AuthSubmitButton(
              text: context.tr('forgetPassword.sendCode'),
              loading: controller.isLoading.value,
              onPressed: controller.isEmailValid.value
                  ? controller.sendCode
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
