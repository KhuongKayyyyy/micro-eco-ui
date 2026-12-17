import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:flutter/material.dart';

/// Translation key of the label for a 1..5 star rating
/// (`review.ratingLabel1` .. `review.ratingLabel5`).
String reviewRatingLabelKey(int rating) =>
    'review.ratingLabel${rating.clamp(1, 5)}';

/// Five tappable stars (48dp targets) for choosing a rating.
class StarRatingInput extends StatelessWidget {
  const StarRatingInput({
    super.key,
    required this.value,
    required this.onChanged,
    this.starSize = 36,
  });

  /// 0 = nothing selected yet.
  final int value;
  final ValueChanged<int> onChanged;
  final double starSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (i) {
        final star = i + 1;
        final selected = star <= value;
        final label = tr(
          'review.starInputLabel',
          namedArgs: {'count': '$star', 'label': tr(reviewRatingLabelKey(star))},
        );
        return Semantics(
          button: true,
          selected: star == value,
          label: label,
          child: ExcludeSemantics(
            child: Tooltip(
              message: label,
              child: InkResponse(
                onTap: () => onChanged(star),
                radius: AppSizes.minTouchTarget / 2,
                child: SizedBox(
                  width: AppSizes.minTouchTarget,
                  height: AppSizes.minTouchTarget,
                  child: AnimatedScale(
                    scale: selected ? 1 : 0.9,
                    duration: AppMotion.duration(context, AppMotion.fast),
                    curve: AppMotion.curve,
                    child: Icon(
                      selected ? Icons.star_rounded : Icons.star_border_rounded,
                      size: starSize,
                      color: selected ? colors.star : colors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
