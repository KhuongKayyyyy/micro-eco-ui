import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:flutter/material.dart';

/// Numbered step indicator ("1 Info  -  2 Payment"). Steps before and at
/// [currentIndex] use the accent colour.
class StepHeader extends StatelessWidget {
  const StepHeader({
    super.key,
    required this.labels,
    required this.currentIndex,
  });

  final List<String> labels;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final children = <Widget>[];
    for (var i = 0; i < labels.length; i++) {
      if (i > 0) {
        children.add(
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              color: i <= currentIndex ? colors.accent : colors.border,
            ),
          ),
        );
      }
      children.add(_Step(
        number: i + 1,
        label: labels[i],
        active: i <= currentIndex,
        current: i == currentIndex,
      ));
    }
    return Container(
      color: colors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: children),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.label,
    required this.active,
    required this.current,
  });

  final int number;
  final String label;
  final bool active;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      selected: current,
      label: '$number. $label',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: AppMotion.duration(context, AppMotion.fast),
            curve: AppMotion.curve,
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? colors.accent : colors.surfaceMuted,
              border: Border.all(
                color: active ? colors.accent : colors.borderStrong,
              ),
            ),
            child: Text(
              '$number',
              style: context.appText.labelLarge?.copyWith(
                color: active ? colors.onAccent : colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.appText.titleSmall?.copyWith(
              color: active ? colors.textPrimary : colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
