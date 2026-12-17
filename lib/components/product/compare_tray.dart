import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/compare_controller.dart';
import 'package:ecommerce_app/common/utils/price_format.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/model/product/compare_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;

/// Floating compare bar shown while the compare tray has at least one item.
/// Place it below the scrollable content (ProductList, Search results) or
/// above the PDP purchase bar so it never covers other sticky controls.
class CompareTray extends StatelessWidget {
  const CompareTray({super.key, this.safeAreaBottom = true});

  /// Pad for the bottom system inset. Turn off when the tray sits above
  /// another bar that already handles the inset.
  final bool safeAreaBottom;

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<CompareController>()) return const SizedBox.shrink();
    final compare = Get.find<CompareController>();
    final colors = context.appColors;
    final text = context.appText;

    return Obx(() {
      final items = compare.items.toList();
      final visible = items.isNotEmpty;
      return AnimatedSize(
        duration: AppMotion.duration(context, AppMotion.medium),
        curve: AppMotion.curve,
        alignment: Alignment.bottomCenter,
        child: !visible
            ? const SizedBox(width: double.infinity)
            : SafeArea(
                top: false,
                bottom: safeAreaBottom,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border(top: BorderSide(color: colors.border)),
                    boxShadow: AppShadows.bar(colors.shadow),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          for (int i = 0; i < CompareController.maxItems; i++)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: i < items.length
                                  ? _FilledSlot(
                                      item: items[i],
                                      onRemove: () =>
                                          compare.remove(items[i].productId),
                                    )
                                  : const _EmptySlot(),
                            ),
                          Expanded(
                            child: Semantics(
                              liveRegion: true,
                              child: AppText(
                                text: context.tr(
                                  'compare.trayCount',
                                  namedArgs: {
                                    'count': '${items.length}',
                                    'max': '${CompareController.maxItems}',
                                  },
                                ),
                                style: text.labelMedium,
                                color: colors.textSecondary,
                                maxLines: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: AppSizes.minTouchTarget,
                              child: OutlinedButton(
                                onPressed: compare.clear,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: colors.textPrimary,
                                  side: BorderSide(color: colors.borderStrong),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: AppRadii.mdAll,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                child: Text(
                                  context.tr('compare.clear'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: SizedBox(
                              height: AppSizes.minTouchTarget,
                              child: FilledButton(
                                onPressed: items.length >=
                                        CompareController.minToCompare
                                    ? compare.openCompare
                                    : null,
                                style: FilledButton.styleFrom(
                                  backgroundColor: colors.accent,
                                  foregroundColor: colors.onAccent,
                                  disabledBackgroundColor: colors.border,
                                  disabledForegroundColor: colors.textMuted,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: AppRadii.mdAll,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                child: Text(
                                  items.length >= CompareController.minToCompare
                                      ? context.tr(
                                          'compare.compareNow',
                                          namedArgs: {
                                            'count': '${items.length}',
                                          },
                                        )
                                      : context.tr('compare.addOneMore'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
      );
    });
  }
}

class _FilledSlot extends StatelessWidget {
  const _FilledSlot({required this.item, required this.onRemove});

  final CompareTrayItem item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final label = context.tr(
      'compare.removeItem',
      namedArgs: {'name': item.name},
    );
    // The whole 56dp slot is the remove target; the x badge is the cue.
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: '$label, ${formatPrice(item.price)}',
        excludeSemantics: true,
        child: InkWell(
          onTap: onRemove,
          borderRadius: AppRadii.smAll,
          child: SizedBox(
            width: 56,
            height: 56,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: colors.surfaceMuted,
                      borderRadius: AppRadii.smAll,
                      border: Border.all(color: colors.border),
                    ),
                    child: CompareThumb(url: item.image),
                  ),
                ),
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: colors.textPrimary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: colors.surface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: context.tr('compare.emptySlot'),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: AppRadii.smAll,
          border: Border.all(color: colors.borderStrong),
        ),
        child: Icon(
          Icons.add_rounded,
          size: AppSizes.iconMd,
          color: colors.textMuted,
        ),
      ),
    );
  }
}

/// Network/asset image with a neutral placeholder, used by the tray and the
/// compare screen.
class CompareThumb extends StatelessWidget {
  const CompareThumb({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final placeholder = Icon(
      Icons.image_not_supported_outlined,
      size: AppSizes.iconSm,
      color: context.appColors.textMuted,
    );
    final path = url.trim();
    if (path.isEmpty) return Center(child: placeholder);
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => Center(child: placeholder),
      );
    }
    return Image.asset(
      path,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Center(child: placeholder),
    );
  }
}
