import 'package:ecommerce_app/components/general/app_button.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;

class FaqSection extends StatelessWidget {
  const FaqSection({super.key});

  static const List<String> _questionKeys = [
    'productList.faqQ1',
    'productList.faqQ2',
    'productList.faqQ3',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppText(
                text: tr('productList.faqTitle'),
                style: context.appText.labelMedium,
                fontWeight: FontWeight.w700,
                color: context.appColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () => Get.toNamed(AppRoutes.faqs),
              style: TextButton.styleFrom(
                foregroundColor: context.appColors.info,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              ),
              child: Row(
                children: [
                  Text(tr('productList.viewAll')),
                  SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded, size: 18),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final key in _questionKeys) ...[
          _FaqQuestionCard(
            question: tr(key),
            onTap: () => Get.toNamed(AppRoutes.faqs),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          decoration: BoxDecoration(
            color: context.appColors.surfaceMuted.withValues(alpha: 0.9),
            borderRadius: AppRadii.lgAll,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: context.appColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.appColors.border),
                    ),
                    child: Icon(
                      Icons.support_agent_rounded,
                      color: context.appColors.danger,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppText(
                      text: tr('productList.faqAskTitle'),
                      style: context.appText.labelMedium,
                      fontWeight: FontWeight.w700,
                      color: context.appColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AppText(
                text: tr('productList.faqAskBody'),
                style: context.appText.bodyMedium,
                fontWeight: FontWeight.w500,
                color: context.appColors.textSecondary,
                maxLines: 5,
              ),
              const SizedBox(height: 14),
              AppButton(
                text: tr('productList.faqAskButton'),
                onTap: () => Get.toNamed(AppRoutes.customerService),
                color: context.appColors.danger,
                borderRadius: 14,
                height: 56,
                style: context.appText.titleLarge,
                fontWeight: FontWeight.w700,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FaqQuestionCard extends StatelessWidget {
  const _FaqQuestionCard({required this.question, required this.onTap});

  final String question;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.lgAll,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
          decoration: BoxDecoration(
            color: context.appColors.surfaceMuted,
            borderRadius: AppRadii.lgAll,
          ),
          child: Row(
            children: [
              Expanded(
                child: AppText(
                  text: question,
                  style: context.appText.bodyMedium,
                  fontWeight: FontWeight.w600,
                  color: context.appColors.textPrimary,
                  maxLines: 2,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: context.appColors.textSecondary,
                size: 34,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
