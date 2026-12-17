import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/model/review/review_model.dart';
import 'package:flutter/material.dart';

/// Bars for 5..1 stars with their counts.
class RatingHistogram extends StatelessWidget {
  const RatingHistogram({super.key, required this.stats});

  final ReviewStats stats;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var star = 5; star >= 1; star--)
          _row(context, colors, star, stats.countByStar[star] ?? 0),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    AppSemanticColors colors,
    int star,
    int count,
  ) {
    final ratio = stats.total == 0 ? 0.0 : count / stats.total;
    return Semantics(
      label: tr(
        'review.histogramRow',
        namedArgs: {'star': '$star', 'count': '$count'},
      ),
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              SizedBox(
                width: 14,
                child: Text(
                  '$star',
                  textAlign: TextAlign.end,
                  style: context.appText.labelSmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
              Icon(Icons.star_rounded, size: 14, color: colors.star),
              const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: AppRadii.smAll,
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 6,
                    backgroundColor: colors.surfaceMuted,
                    color: colors.star,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 28,
                child: Text(
                  '$count',
                  style: context.appText.labelSmall?.copyWith(
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
