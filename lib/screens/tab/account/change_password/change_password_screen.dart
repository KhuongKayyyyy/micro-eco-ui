import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/auth/auth_widgets.dart';
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/components/general/global_app_bar.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/screens/tab/account/change_password/change_password_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;

class ChangePasswordScreen extends BaseScreen<ChangePasswordScreenController> {
  const ChangePasswordScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context) {
    return GlobalAppBar(
      title: context.tr('changePassword.title'),
      isTitleCenter: true,
    );
  }

  @override
  Widget buildBody(BuildContext context) {
    final colors = context.appColors;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('changePassword.subtitle'),
            style: context.appText.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          AuthFieldLabel(context.tr('changePassword.current')),
          Obx(
            () => AuthPasswordField(
              hintText: context.tr('changePassword.currentHint'),
              controller: controller.currentController,
              errorText: controller.currentError.value,
              textInputAction: TextInputAction.next,
              enabled: !controller.isLoading.value,
              onChanged: (_) => controller.clearError(controller.currentError),
            ),
          ),
          const SizedBox(height: 16),
          AuthFieldLabel(context.tr('changePassword.newPassword')),
          Obx(
            () => AuthPasswordField(
              hintText: context.tr('changePassword.newHint'),
              controller: controller.newController,
              errorText: controller.newError.value,
              textInputAction: TextInputAction.next,
              enabled: !controller.isLoading.value,
              onChanged: (_) => controller.clearError(controller.newError),
            ),
          ),
          const SizedBox(height: 8),
          PasswordStrengthHint(strength: controller.strength),
          const SizedBox(height: 16),
          AuthFieldLabel(context.tr('changePassword.confirm')),
          Obx(
            () => AuthPasswordField(
              hintText: context.tr('changePassword.confirmHint'),
              controller: controller.confirmController,
              errorText: controller.confirmError.value,
              textInputAction: TextInputAction.done,
              enabled: !controller.isLoading.value,
              onChanged: (_) => controller.clearError(controller.confirmError),
              onSubmitted: (_) => controller.submit(),
            ),
          ),
          const SizedBox(height: 32),
          Obx(
            () => AuthSubmitButton(
              text: context.tr('changePassword.submit'),
              loading: controller.isLoading.value,
              onPressed: controller.canSubmit.value ? controller.submit : null,
            ),
          ),
        ],
      ),
    );
  }
}
