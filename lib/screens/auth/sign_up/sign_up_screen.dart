import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/auth/auth_widgets.dart';
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/components/general/app_textfield.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/screens/auth/sign_up/sign_up_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignUpScreen extends BaseScreen<SignUpScreenController> {
  const SignUpScreen({super.key});

  @override
  bool get setBottomSafeArea => false;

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
            context.tr('auth.signUp.title'),
            style: context.appText.displaySmall?.copyWith(
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('auth.signUp.subtitle'),
            style: context.appText.bodyLarge?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          AuthFieldLabel(context.tr('auth.signUp.fullName')),
          Obx(
            () => AppTextField(
              hintText: context.tr('auth.signUp.fullNameHint'),
              textController: controller.nameController,
              keyBoardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              errorText: controller.nameError.value,
              enabled: !controller.isLoading.value,
              onChanged: (_) => controller.clearError(controller.nameError),
            ),
          ),
          const SizedBox(height: 16),
          AuthFieldLabel(context.tr('auth.signUp.email')),
          Obx(
            () => AppTextField(
              hintText: context.tr('signIn.emailHint'),
              textController: controller.emailController,
              keyBoardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              errorText: controller.emailError.value,
              enabled: !controller.isLoading.value,
              onChanged: (_) => controller.clearError(controller.emailError),
            ),
          ),
          const SizedBox(height: 16),
          AuthFieldLabel(context.tr('auth.signUp.phone')),
          Obx(
            () => AppTextField(
              hintText: context.tr('auth.signUp.phoneHint'),
              textController: controller.phoneController,
              keyBoardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              errorText: controller.phoneError.value,
              enabled: !controller.isLoading.value,
              onChanged: (_) => controller.clearError(controller.phoneError),
            ),
          ),
          const SizedBox(height: 16),
          AuthFieldLabel(context.tr('auth.signUp.password')),
          Obx(
            () => AuthPasswordField(
              hintText: context.tr('auth.signUp.passwordHint'),
              controller: controller.passwordController,
              errorText: controller.passwordError.value,
              textInputAction: TextInputAction.next,
              enabled: !controller.isLoading.value,
              onChanged: (_) => controller.clearError(controller.passwordError),
            ),
          ),
          const SizedBox(height: 8),
          _StrengthHint(controller: controller),
          const SizedBox(height: 16),
          AuthFieldLabel(context.tr('auth.signUp.confirmPassword')),
          Obx(
            () => AuthPasswordField(
              hintText: context.tr('auth.signUp.confirmPasswordHint'),
              controller: controller.confirmController,
              errorText: controller.confirmError.value,
              textInputAction: TextInputAction.done,
              enabled: !controller.isLoading.value,
              onChanged: (_) => controller.clearError(controller.confirmError),
              onSubmitted: (_) => controller.submit(),
            ),
          ),
          const SizedBox(height: 12),
          _TermsRow(controller: controller),
          const SizedBox(height: 16),
          Obx(
            () => AuthSubmitButton(
              text: context.tr('auth.signUp.submit'),
              loading: controller.isLoading.value,
              onPressed: controller.submit,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(0, AppSizes.minTouchTarget),
              ),
              onPressed: controller.goToSignIn,
              child: Text.rich(
                TextSpan(
                  style: context.appText.bodyMedium,
                  children: [
                    TextSpan(
                      text: context.tr('auth.signUp.hasAccount'),
                      style: TextStyle(color: colors.textSecondary),
                    ),
                    const TextSpan(text: ' '),
                    TextSpan(
                      text: context.tr('auth.signUp.signInLink'),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colors.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StrengthHint extends StatelessWidget {
  const _StrengthHint({required this.controller});

  final SignUpScreenController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Obx(() {
      final level = controller.strength.value;
      if (level == PasswordStrength.empty) {
        return Text(
          context.tr('auth.strength.hint'),
          style: context.appText.bodySmall?.copyWith(
            color: colors.textSecondary,
          ),
        );
      }
      final int filled;
      final Color color;
      final String name;
      switch (level) {
        case PasswordStrength.weak:
          filled = 1;
          color = colors.danger;
          name = context.tr('auth.strength.weak');
        case PasswordStrength.medium:
          filled = 2;
          color = colors.warning;
          name = context.tr('auth.strength.medium');
        default:
          filled = 3;
          color = colors.success;
          name = context.tr('auth.strength.strong');
      }
      final label = context.tr(
        'auth.strength.label',
        namedArgs: {'level': name},
      );
      return Semantics(
        label: label,
        excludeSemantics: true,
        child: Row(
          children: [
            for (var i = 0; i < 3; i++) ...[
              Expanded(
                child: AnimatedContainer(
                  duration: AppMotion.duration(context, AppMotion.fast),
                  height: 4,
                  decoration: BoxDecoration(
                    color: i < filled ? color : colors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (i < 2) const SizedBox(width: 4),
            ],
            const SizedBox(width: 12),
            Text(
              label,
              style: context.appText.bodySmall?.copyWith(color: color),
            ),
          ],
        ),
      );
    });
  }
}

class _TermsRow extends StatelessWidget {
  const _TermsRow({required this.controller});

  final SignUpScreenController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Obx(() {
      final hasError = controller.termsError.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: AppRadii.smAll,
            onTap: () => controller.toggleTerms(!controller.acceptTerms.value),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTouchTarget,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: AppSizes.minTouchTarget,
                    height: AppSizes.minTouchTarget,
                    child: Checkbox(
                      value: controller.acceptTerms.value,
                      activeColor: colors.accent,
                      checkColor: colors.onAccent,
                      side: BorderSide(
                        color: hasError ? colors.danger : colors.borderStrong,
                        width: 1.5,
                      ),
                      onChanged: controller.toggleTerms,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      context.tr('auth.signUp.terms'),
                      style: context.appText.bodyMedium?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (hasError)
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text(
                context.tr('auth.validation.termsRequired'),
                style: context.appText.bodySmall?.copyWith(
                  color: colors.dangerText,
                ),
              ),
            ),
        ],
      );
    });
  }
}
