import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/components/review/rating_histogram.dart';
import 'package:ecommerce_app/components/review/review_card.dart';
import 'package:ecommerce_app/components/review/star_rating_bar.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/model/review/review_model.dart';
import 'package:flutter/material.dart';

/// PDP rating block: average + stars + count from the detail response
/// (`averageRating` / `totalReviews`), star histogram computed from the
/// review list, the latest reviews, "See all" and "Write a review".
class ProductRatingSection extends StatelessWidget {
  const ProductRatingSection({
    super.key,
    required this.averageRating,
    required this.totalReviews,
    this.reviews = const [],
    this.reviewsLoading = false,
    this.onSeeAll,
    this.onWrite,
  });

  static const int previewCount = 3;

  final double? averageRating;
  final int totalReviews;
  final List<ReviewModel> reviews;
  final bool reviewsLoading;
  final VoidCallback? onSeeAll;
  final VoidCallback? onWrite;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final stats = ReviewStats.from(reviews);
    final total = totalReviews > 0 ? totalReviews : stats.total;
    final average = (averageRating != null && averageRating! > 0)
        ? averageRating!
        : stats.average;
    final hasReviews = total > 0 && average > 0;
    final preview = reviews.take(previewCount).toList();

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
          if (hasReviews) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 104,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          AppText(
                            text: average.toStringAsFixed(1),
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
                        ],
                      ),
                      StarRatingBar(
                        rating: average,
                        size: 16,
                        semanticLabel: context.tr(
                          'review.averageSemantic',
                          namedArgs: {'value': average.toStringAsFixed(1)},
                        ),
                      ),
                      const SizedBox(height: 2),
                      AppText(
                        text: context.tr(
                          'productDetail.ratingTotalReviews',
                          namedArgs: {'count': '$total'},
                        ),
                        style: context.appText.labelSmall,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: stats.total > 0
                      ? RatingHistogram(stats: stats)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
            if (reviewsLoading && preview.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
            for (final review in preview) ...[
              Divider(height: 1, color: colors.border),
              ReviewCard(review: review, maxContentLines: 3),
            ],
          ] else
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
          const SizedBox(height: 12),
          // Stacked full-width buttons: the "See all (n)" label is too long to
          // share a row on small phones and the back-to-top FAB sits bottom-right.
          Column(
            children: [
              if (hasReviews && onSeeAll != null) ...[
                SizedBox(
                    width: double.infinity,
                    height: AppSizes.minTouchTarget,
                    child: OutlinedButton(
                      onPressed: onSeeAll,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.textPrimary,
                        side: BorderSide(color: colors.borderStrong),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadii.mdAll,
                        ),
                      ),
                      child: Text(
                        context.tr(
                          'review.seeAll',
                          namedArgs: {'count': '$total'},
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.appText.titleSmall?.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                ),
                const SizedBox(height: 8),
              ],
              if (onWrite != null)
                SizedBox(
                    width: double.infinity,
                    height: AppSizes.minTouchTarget,
                    child: FilledButton(
                      onPressed: onWrite,
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.accent,
                        foregroundColor: colors.onAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadii.mdAll,
                        ),
                      ),
                      child: Text(
                        context.tr('review.writeButton'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.appText.titleSmall?.copyWith(
                          color: colors.onAccent,
                        ),
                      ),
                    ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
