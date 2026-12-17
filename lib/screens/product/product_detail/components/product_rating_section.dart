import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:flutter/material.dart';

/// Rating summary of the PDP built from `averageRating` / `totalReviews`
/// of the detail response.
// TODO(phase-7): load GET api/v1/products/{productId}/reviews and show the
// review list, star distribution and the write-review flow.
class ProductRatingSection extends StatelessWidget {
  const ProductRatingSection({
    super.key,
    required this.averageRating,
    required this.totalReviews,
  });

  final double? averageRating;
  final int totalReviews;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasReviews = totalReviews > 0 && averageRating != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadii.smAll,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            text: context.tr('productDetail.ratingTitle'),
            style: context.appText.bodySmall,
            fontWeight: FontWeight.w800,
            color: colors.textPrimary,
          ),
          const SizedBox(height: 8),
          if (hasReviews)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AppText(
                  text: averageRating!.toStringAsFixed(1),
                  style: context.appText.headlineSmall,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
                AppText(
                  text: '/5',
                  style: context.appText.titleMedium,
                  fontWeight: FontWeight.w500,
                  color: colors.textMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StarRow(rating: averageRating!, starSize: 16),
                      const SizedBox(height: 2),
                      AppText(
                        text: context.tr(
                          'productDetail.ratingTotalReviews',
                          namedArgs: {'count': '$totalReviews'},
                        ),
                        style: context.appText.labelSmall,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Icon(
                  Icons.rate_review_outlined,
                  size: AppSizes.iconMd,
                  color: colors.textMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        text: context.tr('productDetail.noReviewsYet'),
                        style: context.appText.bodyMedium,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                      AppText(
                        text: context.tr('productDetail.noReviewsHint'),
                        style: context.appText.labelSmall,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                        textAlign: TextAlign.left,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.rating, required this.starSize});

  final double rating;
  final double starSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      children: List.generate(5, (i) {
        final IconData icon;
        if (rating >= i + 1) {
          icon = Icons.star_rounded;
        } else if (rating >= i + 0.5) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_border_rounded;
        }
        return Icon(icon, color: colors.star, size: starSize);
      }),
    );
  }
}
