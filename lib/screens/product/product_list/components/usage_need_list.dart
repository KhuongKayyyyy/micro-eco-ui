import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/screens/product/product_list/components/filter_pop_up.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:flutter/material.dart';

/// Horizontal "shop by need" cards backed by [kUsageNeedOptions].
class UsageNeedList extends StatelessWidget {
  const UsageNeedList({
    super.key,
    required this.selected,
    required this.onToggle,
  });

  final List<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    if (kUsageNeedOptions.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: context.tr('productList.shopByNeed'),
          style: context.appText.titleMedium,
          fontWeight: FontWeight.w700,
          color: context.appColors.textPrimary,
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: kUsageNeedOptions.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final value = kUsageNeedOptions[index];
              final isSelected = selected.contains(value);
              return Semantics(
                button: true,
                selected: isSelected,
                child: InkWell(
                  onTap: () => onToggle(value),
                  borderRadius: AppRadii.mdAll,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 88),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? context.appColors.accent.withValues(alpha: 0.08)
                          : context.appColors.surface,
                      borderRadius: AppRadii.mdAll,
                      border: Border.all(
                        color: isSelected
                            ? context.appColors.accent
                            : context.appColors.border,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: AppText(
                      text: filterOptionLabel(value),
                      style: context.appText.bodyMedium,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? context.appColors.accent
                          : context.appColors.textPrimary,
                      maxLines: 1,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
