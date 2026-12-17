import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:flutter/material.dart';

/// One step of a [TimelineStepper].
class TimelineStep {
  const TimelineStep({required this.title, this.subtitle, this.at});

  final String title;
  final String? subtitle;
  final DateTime? at;
}

/// Vertical list of events, newest first. The first step is highlighted as
/// the current state; older steps use muted colours.
class TimelineStepper extends StatelessWidget {
  const TimelineStepper({super.key, required this.steps});

  final List<TimelineStep> steps;

  static String formatTime(BuildContext context, DateTime at) =>
      DateFormat('HH:mm dd/MM/yyyy', context.locale.toString()).format(at);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 24,
                  child: Column(
                    children: [
                      const SizedBox(height: 4),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == 0 ? colors.accent : colors.borderStrong,
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(width: 2, color: colors.border),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < steps.length - 1 ? 16 : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].title,
                          style: context.appText.titleSmall?.copyWith(
                            color: i == 0
                                ? colors.textPrimary
                                : colors.textSecondary,
                          ),
                        ),
                        if ((steps[i].subtitle ?? '').isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            steps[i].subtitle!,
                            style: context.appText.bodySmall?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ],
                        if (steps[i].at != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            formatTime(context, steps[i].at!),
                            style: context.appText.labelMedium?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
