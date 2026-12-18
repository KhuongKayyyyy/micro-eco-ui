import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/utils/form_validators.dart';
import 'package:ecommerce_app/components/general/app_textfield.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Small label shown above an auth form field.
class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: context.appText.labelLarge?.copyWith(
          color: context.appColors.textPrimary,
        ),
      ),
    );
  }
}

/// Three-bar strength meter shown under a new-password field.
class PasswordStrengthHint extends StatelessWidget {
  const PasswordStrengthHint({super.key, required this.strength});

  final Rx<PasswordStrength> strength;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Obx(() {
      final level = strength.value;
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
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.appText.bodySmall?.copyWith(color: color),
              ),
            ),
          ],
        ),
      );
    });
  }
}

/// Password input with a show/hide toggle.
class AuthPasswordField extends StatefulWidget {
  const AuthPasswordField({
    super.key,
    required this.controller,
    required this.hintText,
    this.errorText,
    this.textInputAction,
    this.onSubmitted,
    this.onChanged,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String hintText;
  final String? errorText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final label = _obscure ? tr('auth.showPassword') : tr('auth.hidePassword');
    return AppTextField(
      hintText: widget.hintText,
      textController: widget.controller,
      obscureText: _obscure,
      errorText: widget.errorText,
      textInputAction: widget.textInputAction,
      onSubmmited: widget.onSubmitted,
      onChanged: widget.onChanged,
      enabled: widget.enabled,
      keyBoardType: TextInputType.visiblePassword,
      suffixIcon: IconButton(
        tooltip: label,
        constraints: const BoxConstraints(
          minWidth: AppSizes.minTouchTarget,
          minHeight: AppSizes.minTouchTarget,
        ),
        icon: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: AppSizes.iconMd,
          color: context.appColors.textSecondary,
        ),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    );
  }
}

/// Full-width primary button with a loading state. Taps are ignored while
/// [loading] or when [onPressed] is null.
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.loading = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: colors.onAccent,
          disabledBackgroundColor: colors.surfaceMuted,
          disabledForegroundColor: colors.textSecondary,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
        ),
        child: AnimatedSwitcher(
          duration: AppMotion.duration(context, AppMotion.fast),
          child: loading
              ? SizedBox(
                  key: const ValueKey('loading'),
                  width: AppSizes.iconMd,
                  height: AppSizes.iconMd,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: colors.textSecondary,
                    semanticsLabel: tr('signIn.loading'),
                  ),
                )
              : Text(
                  text,
                  key: const ValueKey('label'),
                  // The text style carries its own colour, so set it explicitly
                  // to match the enabled/disabled button colours.
                  style: context.appText.titleMedium?.copyWith(
                    color: onPressed == null ? colors.textSecondary : colors.onAccent,
                  ),
                ),
        ),
      ),
    );
  }
}
