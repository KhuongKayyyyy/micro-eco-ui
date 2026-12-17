import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:flutter/material.dart';

/// Row of jump tabs (description / specifications / reviews).
class ProductSectionTabs extends StatelessWidget {
  const ProductSectionTabs({
    super.key,
    required this.labels,
    required this.onTaps,
  });

  final List<String> labels;
  final List<VoidCallback> onTaps;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(color: colors.border),
          bottom: BorderSide(color: colors.border),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                label: labels[i],
                excludeSemantics: true,
                child: InkWell(
                  onTap: onTaps[i],
                  child: SizedBox(
                    height: AppSizes.minTouchTarget,
                    child: Center(
                      child: AppText(
                        text: labels[i],
                        style: context.appText.bodyMedium,
                        fontWeight: FontWeight.w600,
                        color: colors.accent,
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Primary call-to-action button of the purchase bar (disabled when
/// [onTap] is null).
class PurchaseFilledButton extends StatelessWidget {
  const PurchaseFilledButton({super.key, required this.text, this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: text,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mdAll,
        child: Container(
          height: AppSizes.minTouchTarget,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: enabled ? colors.accent : colors.surfaceMuted,
            borderRadius: AppRadii.mdAll,
            border: enabled ? null : Border.all(color: colors.border),
          ),
          child: AppText(
            text: text,
            style: context.appText.labelLarge,
            color: enabled ? colors.onAccent : colors.textMuted,
            maxLines: 1,
          ),
        ),
      ),
    );
  }
}

/// Outlined icon-only button of the purchase bar (48x48 target, tooltip).
class PurchaseIconButton extends StatelessWidget {
  const PurchaseIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final enabled = onTap != null;
    final tint = enabled ? colors.accent : colors.textMuted;
    return Semantics(
      button: true,
      enabled: enabled,
      label: tooltip,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.mdAll,
          child: Container(
            width: AppSizes.minTouchTarget,
            height: AppSizes.minTouchTarget,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: enabled ? colors.surface : colors.surfaceMuted,
              borderRadius: AppRadii.mdAll,
              border: Border.all(
                color: enabled ? colors.accent : colors.border,
                width: 1.3,
              ),
            ),
            child: Icon(icon, color: tint, size: AppSizes.iconMd),
          ),
        ),
      ),
    );
  }
}

/// Error / empty state with a next action.
class ProductMessageState extends StatelessWidget {
  const ProductMessageState({
    super.key,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(
              text: message,
              style: context.appText.bodyMedium,
              color: colors.textSecondary,
              textAlign: TextAlign.center,
              maxLines: 4,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                minimumSize: const Size(
                  AppSizes.minTouchTarget,
                  AppSizes.minTouchTarget,
                ),
                foregroundColor: colors.accent,
              ),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
