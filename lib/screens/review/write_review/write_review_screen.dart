import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/review/star_rating_input.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/screens/review/write_review/write_review_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;

/// Rating (5 stars with labels) + comment. The backend has no attribute
/// fields (performance, battery...), so no attribute chips are shown.
class WriteReviewScreen extends GetView<WriteReviewScreenController> {
  const WriteReviewScreen({super.key});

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
          icon: Icon(Icons.close_rounded, color: colors.textPrimary),
        ),
        title: Text(
          tr('review.writeTitle'),
          style: context.appText.headlineSmall?.copyWith(
            color: colors.textPrimary,
          ),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadii.mdAll,
              ),
              child: Column(
                children: [
                  if (controller.productName.isNotEmpty) ...[
                    Text(
                      controller.productName,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.appText.titleSmall?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    tr('review.ratingQuestion'),
                    style: context.appText.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Obx(() {
                    final value = controller.rating.value;
                    final showError = controller.showErrors.value;
                    return Column(
                      children: [
                        StarRatingInput(
                          value: value,
                          onChanged: controller.setRating,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          value == 0
                              ? (showError
                                    ? tr('review.errorRatingRequired')
                                    : tr('review.ratingHint'))
                              : tr(reviewRatingLabelKey(value)),
                          style: context.appText.titleSmall?.copyWith(
                            color: value == 0
                                ? (showError
                                      ? colors.dangerText
                                      : colors.textMuted)
                                : colors.textPrimary,
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadii.mdAll,
              ),
              child: Obx(() {
                final length = controller.contentLength.value;
                final showError =
                    controller.showErrors.value &&
                    !WriteReviewScreenController.isContentLengthValid(length);
                return TextField(
                  controller: controller.contentController,
                  minLines: 5,
                  maxLines: 10,
                  maxLength: WriteReviewScreenController.maxContentLength,
                  textCapitalization: TextCapitalization.sentences,
                  style: context.appText.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    labelText: tr('review.contentLabel'),
                    hintText: tr('review.contentHint'),
                    alignLabelWithHint: true,
                    errorText: showError
                        ? tr(
                            'review.errorContentShort',
                            namedArgs: {
                              'count':
                                  '${WriteReviewScreenController.minContentLength}',
                            },
                          )
                        : null,
                    helperText: showError
                        ? null
                        : tr(
                            'review.contentMinHelper',
                            namedArgs: {
                              'count':
                                  '${WriteReviewScreenController.minContentLength}',
                            },
                          ),
                    border: OutlineInputBorder(borderRadius: AppRadii.smAll),
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            Text(
              tr('review.publishNote'),
              style: context.appText.labelSmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: colors.surface,
          boxShadow: AppShadows.bar(colors.shadow),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: AppSizes.minTouchTarget,
            child: Obx(() {
              final busy = controller.isSubmitting.value;
              return FilledButton(
                onPressed: busy ? null : controller.submit,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: colors.onAccent,
                  disabledBackgroundColor: colors.accent,
                  shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
                ),
                child: busy
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.onAccent,
                        ),
                      )
                    : Text(
                        tr('review.submit'),
                        style: context.appText.titleSmall?.copyWith(
                          color: colors.onAccent,
                        ),
                      ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
