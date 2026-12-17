import 'package:ecommerce_app/components/auth/auth_widgets.dart';
import 'package:ecommerce_app/components/auth/facebook_login_button.dart';
import 'package:ecommerce_app/components/auth/google_login_button.dart';
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/components/general/app_textfield.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/screens/auth/sign_in/sign_in_controller.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:get/get.dart';

class SignInScreen extends BaseScreen<SignInController> {
  const SignInScreen({super.key});

  static const double bottomBarHeight = 64.0;

  ///
  /// Init
  ///
  @override
  void onInit(BuildContext context) {
    super.onInit(context);
    // Reset form when returning to sign in screen - defer to after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.resetFormForNewLogin();
    });
  }

  ///
  /// Dispose
  ///
  @override
  void onDispose(BuildContext context) {
    super.onDispose(context);
  }

  ///
  /// Screen body
  ///
  @override
  Widget buildBody(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr("signIn.title"),
                style: context.appText.displaySmall?.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.tr("signIn.subtitle"),
                style: context.appText.bodyLarge?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
              _buildEmailLoginSection(context),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Obx(
                  () => AuthSubmitButton(
                    text: context.tr('signIn.login'),
                    loading: controller.isLoading.value,
                    onPressed: controller.isLoginEnabled.value
                        ? controller.signInWithEmail
                        : null,
                  ),
                ),
              ),
              _buildDivision(context),
              const SizedBox(height: 30),
              _buildSocialLoginSection(context),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: SizedBox(
          height: bottomBarHeight,
          child: Center(
            child: InkWell(
              onTap: controller.gotoSignUp,
              borderRadius: AppRadii.smAll,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.minTouchTarget,
                ),
                child: Center(
                  widthFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text.rich(
                      TextSpan(
                        style: context.appText.bodyMedium,
                        children: [
                          TextSpan(
                            text: context.tr('signIn.noAccount'),
                            style: TextStyle(color: colors.textSecondary),
                          ),
                          const TextSpan(text: ' '),
                          TextSpan(
                            text: context.tr('signIn.join'),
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
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivision(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        children: [
          Expanded(
            child: Divider(color: colors.border, thickness: 1, height: 1),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              context.tr('signIn.or'),
              style: context.appText.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Divider(color: colors.border, thickness: 1, height: 1),
          ),
        ],
      ),
    );
  }

  Widget _buildEmailLoginSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthFieldLabel(context.tr('signIn.email')),
        Obx(
          () => AppTextField(
            hintText: context.tr('signIn.emailHint'),
            textController: controller.emailController,
            keyBoardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            errorText: controller.emailError.value,
            enabled: !controller.isLoading.value,
          ),
        ),
        const SizedBox(height: 20),
        AuthFieldLabel(context.tr('signIn.password')),
        Obx(
          () => AuthPasswordField(
            hintText: context.tr('signIn.password'),
            controller: controller.passwordController,
            errorText: controller.passwordError.value,
            textInputAction: TextInputAction.done,
            enabled: !controller.isLoading.value,
            onSubmitted: (_) => controller.signInWithEmail(),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(0, AppSizes.minTouchTarget),
              foregroundColor: context.appColors.accent,
            ),
            onPressed: controller.gotoForgetPassword,
            child: Text(
              context.tr('signIn.forgotPassword'),
              style: context.appText.bodyMedium,
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildSocialLoginSection(BuildContext context) {
    return Column(
      children: [
        GoogleLoginButton(onTap: () {}),
        const SizedBox(height: 20),
        FacebookLoginButton(onTap: () {}),
      ],
    );
  }
}
