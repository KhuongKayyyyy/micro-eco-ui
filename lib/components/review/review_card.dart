import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/review/star_rating_bar.dart';
import 'package:ecommerce_app/components/review/star_rating_input.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/model/review/review_model.dart';
import 'package:flutter/material.dart';

/// Relative "x days ago" text for a review date.
String reviewRelativeTime(DateTime? at) {
  if (at == null) return '';
  final diff = DateTime.now().difference(at);
  if (diff.inMinutes < 1) return tr('review.timeJustNow');
  if (diff.inHours < 1) {
    return tr('review.timeMinutes', namedArgs: {'count': '${diff.inMinutes}'});
  }
  if (diff.inDays < 1) {
    return tr('review.timeHours', namedArgs: {'count': '${diff.inHours}'});
  }
  if (diff.inDays < 30) {
    return tr('review.timeDays', namedArgs: {'count': '${diff.inDays}'});
  }
  if (diff.inDays < 365) {
    return tr(
      'review.timeMonths',
      namedArgs: {'count': '${diff.inDays ~/ 30}'},
    );
  }
  return tr('review.timeYears', namedArgs: {'count': '${diff.inDays ~/ 365}'});
}

/// One review: avatar initial, masked user, stars + label, text, date,
/// optional helpful / report actions.
class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    required this.review,
    this.voted = false,
    this.onHelpful,
    this.onReport,
    this.maxContentLines,
  });

  final ReviewModel review;
  final bool voted;
  final VoidCallback? onHelpful;
  final VoidCallback? onReport;
  final int? maxContentLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final time = reviewRelativeTime(review.createdAt);
    final ratingLabel = tr(reviewRatingLabelKey(review.rating));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: colors.surfaceMuted,
                  child: Text(
                    review.initial,
                    style: context.appText.titleSmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.appText.titleSmall?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    if (time.isNotEmpty)
                      Text(
                        time,
                        style: context.appText.labelSmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              if (onReport != null)
                IconButton(
                  tooltip: tr('review.moreActions'),
                  onPressed: onReport,
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: colors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              StarRatingBar(
                rating: review.rating.toDouble(),
                size: 16,
                semanticLabel: tr(
                  'review.starsSemantic',
                  namedArgs: {'count': '${review.rating}'},
                ),
              ),
              Text(
                ratingLabel,
                style: context.appText.labelMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (review.verifiedPurchase)
                _Tag(
                  icon: Icons.verified_rounded,
                  text: tr('review.verifiedPurchase'),
                  color: colors.successText,
                ),
              if (review.isPending)
                _Tag(
                  icon: Icons.schedule_rounded,
                  text: tr('review.pendingTag'),
                  color: colors.warningText,
                ),
            ],
          ),
          if (review.title.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              review.title.trim(),
              style: context.appText.bodyMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (review.content.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              review.content.trim(),
              maxLines: maxContentLines,
              overflow: maxContentLines == null ? null : TextOverflow.ellipsis,
              style: context.appText.bodyMedium?.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ],
          if (review.hasImages) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: review.images.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ClipRRect(
                  borderRadius: AppRadii.smAll,
                  child: Image.network(
                    review.images[i],
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    semanticLabel: tr('review.photo'),
                    errorBuilder: (_, _, _) => Container(
                      width: 64,
                      height: 64,
                      color: colors.surfaceMuted,
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (onHelpful != null) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: voted ? null : onHelpful,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, AppSizes.minTouchTarget),
                  foregroundColor: colors.textSecondary,
                  disabledForegroundColor: colors.accent,
                ),
                icon: Icon(
                  voted ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                  size: AppSizes.iconSm,
                ),
                label: Text(
                  tr(
                    'review.helpful',
                    namedArgs: {'count': '${review.helpfulCount}'},
                  ),
                  style: context.appText.labelMedium,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 2),
        Text(
          text,
          style: context.appText.labelSmall?.copyWith(color: color),
        ),
      ],
    );
  }
}
