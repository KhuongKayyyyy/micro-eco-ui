import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/general/empty_state.dart';
import 'package:ecommerce_app/components/review/rating_histogram.dart';
import 'package:ecommerce_app/components/review/review_card.dart';
import 'package:ecommerce_app/components/review/star_rating_bar.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/data/service/review_service.dart';
import 'package:ecommerce_app/model/review/review_model.dart';
import 'package:ecommerce_app/screens/review/review_list/review_list_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;

/// Report choices shown in the sheet (translation key -> backend reason).
const List<(String, ReviewReportReason)> _reportReasons = [
  ('review.reportReasonSpam', ReviewReportReason.spam),
  ('review.reportReasonOffensive', ReviewReportReason.offensive),
  ('review.reportReasonIncorrect', ReviewReportReason.incorrect),
  ('review.reportReasonOther', ReviewReportReason.other),
];

class ReviewListScreen extends GetView<ReviewListScreenController> {
  const ReviewListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.surfaceMuted,
      appBar: AppBar(
        backgroundColor: colors.surface,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          tooltip: tr('common.back'),
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: colors.textPrimary,
          ),
        ),
        title: Column(
          children: [
            Text(
              tr('review.listTitle'),
              style: context.appText.headlineSmall?.copyWith(
                color: colors.textPrimary,
              ),
            ),
            if (controller.productName.isNotEmpty)
              Text(
                controller.productName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.appText.labelSmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: _WriteBar(onTap: controller.writeReview),
      body: Obx(() {
        final loading = controller.isLoading.value;
        final error = controller.errorMessage.value;
        final all = controller.all.toList();
        final filter = controller.filter.value;
        final voted = controller.voted.toSet();
        controller.visibleCount.value;

        if (loading && all.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (error != null && all.isEmpty) {
          return EmptyState(
            icon: Icons.cloud_off_rounded,
            title: tr('review.errorLoad'),
            message: error,
            actionLabel: tr('common.retry'),
            onAction: controller.load,
          );
        }
        if (all.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => controller.load(silent: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 48),
                EmptyState(
                  icon: Icons.rate_review_outlined,
                  title: tr('review.emptyTitle'),
                  message: tr('review.emptyMessage'),
                ),
              ],
            ),
          );
        }

        final visible = controller.visible;
        final hasMore = controller.hasMore;
        return RefreshIndicator(
          onRefresh: () => controller.load(silent: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              _SummaryCard(stats: controller.stats),
              const SizedBox(height: 12),
              _FilterChips(
                current: filter,
                showPhotos: controller.hasAnyPhotos,
                countFor: controller.countFor,
                onSelect: controller.setFilter,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadii.mdAll,
                ),
                child: visible.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(
                            tr('review.emptyFiltered'),
                            textAlign: TextAlign.center,
                            style: context.appText.bodyMedium?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < visible.length; i++) ...[
                            if (i > 0) Divider(height: 1, color: colors.border),
                            ReviewCard(
                              review: visible[i],
                              voted: voted.contains(visible[i].id),
                              onHelpful: () =>
                                  controller.voteHelpful(visible[i]),
                              onReport: () =>
                                  _showReportSheet(context, visible[i]),
                            ),
                          ],
                        ],
                      ),
              ),
              if (hasMore) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: AppSizes.minTouchTarget,
                  child: OutlinedButton(
                    onPressed: controller.loadMore,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.textPrimary,
                      side: BorderSide(color: colors.borderStrong),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadii.mdAll,
                      ),
                    ),
                    child: Text(
                      tr('review.loadMore'),
                      style: context.appText.titleSmall?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      }),
    );
  }

  Future<void> _showReportSheet(
    BuildContext context,
    ReviewModel review,
  ) async {
    final colors = context.appColors;
    final reason = await showModalBottomSheet<ReviewReportReason>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTop),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                tr('review.reportTitle'),
                style: ctx.appText.titleMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final (key, value) in _reportReasons)
              ListTile(
                minTileHeight: AppSizes.minTouchTarget,
                leading: Icon(Icons.flag_outlined, color: colors.textSecondary),
                title: Text(
                  tr(key),
                  style: ctx.appText.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                onTap: () => Navigator.of(ctx).pop(value),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (reason != null) await controller.report(review, reason);
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.stats});

  final ReviewStats stats;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadii.mdAll,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 104,
            child: Column(
              children: [
                Text(
                  '${stats.average.toStringAsFixed(1)}/5',
                  style: context.appText.headlineSmall?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                StarRatingBar(
                  rating: stats.average,
                  size: 16,
                  semanticLabel: tr(
                    'review.averageSemantic',
                    namedArgs: {'value': stats.average.toStringAsFixed(1)},
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tr(
                    'review.totalCount',
                    namedArgs: {'count': '${stats.total}'},
                  ),
                  textAlign: TextAlign.center,
                  style: context.appText.labelSmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(child: RatingHistogram(stats: stats)),
        ],
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.current,
    required this.showPhotos,
    required this.countFor,
    required this.onSelect,
  });

  final ReviewFilter current;
  final bool showPhotos;
  final int Function(ReviewFilter) countFor;
  final ValueChanged<ReviewFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final options = <(ReviewFilter, String)>[
      (const ReviewFilter(), tr('review.filterAll')),
      if (showPhotos)
        (const ReviewFilter(photos: true), tr('review.filterPhotos')),
      for (var s = 5; s >= 1; s--)
        (
          ReviewFilter(star: s),
          tr('review.filterStar', namedArgs: {'count': '$s'}),
        ),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (f, label) in options)
          ChoiceChip(
            label: Text('$label (${countFor(f)})'),
            selected: f == current,
            onSelected: (_) => onSelect(f),
            showCheckmark: false,
            materialTapTargetSize: MaterialTapTargetSize.padded,
            backgroundColor: colors.surface,
            selectedColor: colors.surface,
            side: BorderSide(
              color: f == current ? colors.accent : colors.border,
            ),
            labelStyle: context.appText.labelMedium?.copyWith(
              color: f == current ? colors.accent : colors.textPrimary,
            ),
            shape: RoundedRectangleBorder(borderRadius: AppRadii.smAll),
          ),
      ],
    );
  }
}

class _WriteBar extends StatelessWidget {
  const _WriteBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: AppShadows.bar(colors.shadow),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSizes.minTouchTarget,
          child: FilledButton.icon(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: colors.accent,
              foregroundColor: colors.onAccent,
              shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
            ),
            icon: Icon(Icons.edit_outlined, color: colors.onAccent),
            label: Text(
              tr('review.writeButton'),
              style: context.appText.titleSmall?.copyWith(
                color: colors.onAccent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
