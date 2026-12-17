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

/// Primary call-to-action button of the purchase bar.
class PurchaseFilledButton extends StatelessWidget {
  const PurchaseFilledButton({super.key, required this.text, this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      button: true,
      label: text,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mdAll,
        child: Container(
          height: AppSizes.minTouchTarget,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.accent,
            borderRadius: AppRadii.mdAll,
          ),
          child: AppText(
            text: text,
            style: context.appText.labelLarge,
            color: colors.onAccent,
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
    return Semantics(
      button: true,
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
              color: colors.surface,
              borderRadius: AppRadii.mdAll,
              border: Border.all(color: colors.accent, width: 1.3),
            ),
            child: Icon(icon, color: colors.accent, size: AppSizes.iconMd),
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
