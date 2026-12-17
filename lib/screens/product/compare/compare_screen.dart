import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/utils/price_format.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/components/general/empty_state.dart';
import 'package:ecommerce_app/components/product/compare_tray.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/model/product/compare_model.dart';
import 'package:ecommerce_app/screens/product/compare/compare_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:skeletonizer/skeletonizer.dart';

/// Side-by-side product comparison (route `/compare`).
///
/// Layout: a pinned header with one column per product, then spec groups.
/// Each spec row shows its label as a full-width line above the values so
/// the label is always visible and the product columns keep the full width.
/// Columns have a minimum width; on very narrow phones the whole table
/// scrolls horizontally (header and rows together).
class CompareScreen extends GetView<CompareScreenController> {
  const CompareScreen({super.key});

  static const double _minColumnWidth = 104;
  static const double _hPadding = 12;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          tooltip: context.tr('common.back'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: AppText(
          text: context.tr('compare.title'),
          style: context.appText.titleLarge,
          fontWeight: FontWeight.w700,
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
          final loading = controller.isLoading.value;
          final error = controller.errorMessage.value;
          final products = controller.products.toList();
          final highlight = controller.highlightDifferences.value;
          final onlyDiff = controller.onlyDifferences.value;
          final adding = controller.addingProductId.value;

          if (loading) return const _CompareSkeleton();
          if (error != null) {
            return EmptyState(
              icon: Icons.cloud_off_rounded,
              title: context.tr('compare.errorTitle'),
              message: error,
              actionLabel: context.tr('common.retry'),
              onAction: controller.load,
            );
          }
          if (products.length < 2) {
            return EmptyState(
              icon: Icons.compare_arrows_rounded,
              title: context.tr('compare.emptyTitle'),
              message: context.tr('compare.emptyMessage'),
              actionLabel: context.tr('compare.emptyAction'),
              onAction: () => Get.back(),
            );
          }

          final groups = controller.groups;
          return LayoutBuilder(
            builder: (context, constraints) {
              final available = constraints.maxWidth - _hPadding * 2;
              final columnWidth = math.max(
                _minColumnWidth,
                available / products.length,
              );
              final tableWidth = columnWidth * products.length + _hPadding * 2;
              final table = SizedBox(
                width: math.max(tableWidth, constraints.maxWidth),
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: _Toggles(
                        width: constraints.maxWidth,
                        highlight: highlight,
                        onlyDifferences: onlyDiff,
                        onHighlight: (v) =>
                            controller.highlightDifferences.value = v,
                        onOnlyDifferences: (v) =>
                            controller.onlyDifferences.value = v,
                      ),
                    ),
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _HeaderDelegate(
                        extent: _ProductHeader.extent(context),
                        child: _ProductHeader(
                          products: products,
                          columnWidth: columnWidth,
                          addingProductId: adding,
                          onRemove: controller.removeProduct,
                          onOpen: controller.openProduct,
                          onAddToCart: controller.addToCart,
                        ),
                      ),
                    ),
                    for (final group in groups)
                      ..._groupSlivers(
                        context,
                        group: group,
                        columnWidth: columnWidth,
                        highlight: highlight,
                        onlyDifferences: onlyDiff,
                        labelWidth: constraints.maxWidth - _hPadding * 2,
                      ),
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  ],
                ),
              );
              if (tableWidth <= constraints.maxWidth) return table;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: table,
              );
            },
          );
        }),
      ),
    );
  }

  List<Widget> _groupSlivers(
    BuildContext context, {
    required CompareGroup group,
    required double columnWidth,
    required bool highlight,
    required bool onlyDifferences,
    required double labelWidth,
  }) {
    final rows = onlyDifferences
        ? group.rows.where((r) => r.differs).toList()
        : group.rows;
    if (rows.isEmpty) return const [];
    final colors = context.appColors;
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_hPadding, 16, _hPadding, 6),
          child: SizedBox(
            width: labelWidth,
            child: Semantics(
              header: true,
              child: AppText(
                text: group.title,
                style: context.appText.titleMedium,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
                maxLines: 2,
              ),
            ),
          ),
        ),
      ),
      SliverList.builder(
        itemCount: rows.length,
        itemBuilder: (context, index) => _SpecRow(
          row: rows[index],
          columnWidth: columnWidth,
          labelWidth: labelWidth,
          tinted: highlight && rows[index].differs,
        ),
      ),
    ];
  }
}

class _Toggles extends StatelessWidget {
  const _Toggles({
    required this.width,
    required this.highlight,
    required this.onlyDifferences,
    required this.onHighlight,
    required this.onOnlyDifferences,
  });

  final double width;
  final bool highlight;
  final bool onlyDifferences;
  final ValueChanged<bool> onHighlight;
  final ValueChanged<bool> onOnlyDifferences;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    Widget tile(String label, bool value, ValueChanged<bool> onChanged) {
      return SwitchListTile.adaptive(
        value: value,
        onChanged: onChanged,
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        activeTrackColor: colors.accent,
        title: AppText(
          text: label,
          style: context.appText.bodyMedium,
          color: colors.textPrimary,
          maxLines: 2,
        ),
      );
    }

    // Keep the toggles at viewport width even when the table scrolls.
    return Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: width,
        child: Column(
          children: [
            tile(context.tr('compare.highlightDifferences'), highlight,
                onHighlight),
            tile(context.tr('compare.onlyDifferences'), onlyDifferences,
                onOnlyDifferences),
          ],
        ),
      ),
    );
  }
}

class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  _HeaderDelegate({required this.extent, required this.child});

  final double extent;
  final Widget child;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    return SizedBox(height: extent, child: child);
  }

  @override
  bool shouldRebuild(covariant _HeaderDelegate oldDelegate) => true;
}

class _ProductHeader extends StatelessWidget {
  const _ProductHeader({
    required this.products,
    required this.columnWidth,
    required this.addingProductId,
    required this.onRemove,
    required this.onOpen,
    required this.onAddToCart,
  });

  final List<CompareProduct> products;
  final double columnWidth;
  final String? addingProductId;
  final ValueChanged<String> onRemove;
  final ValueChanged<String> onOpen;
  final ValueChanged<CompareProduct> onAddToCart;

  static const double _imageSize = 64;

  /// Fixed header height that grows with the (clamped) text scale.
  static double extent(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    // The add button uses tapTargetSize.padded, so it takes 48dp, not 40.
    return 8 + _imageSize + 6 + 40 * scale + 22 * scale + 6 + 48 + 12;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.border)),
        boxShadow: AppShadows.card(colors.shadow),
      ),
      padding: const EdgeInsets.symmetric(horizontal: CompareScreen._hPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final p in products)
            SizedBox(
              width: columnWidth,
              child: _ProductColumn(
                product: p,
                adding: addingProductId == p.id,
                busy: addingProductId != null,
                onRemove: () => onRemove(p.id),
                onOpen: () => onOpen(p.id),
                onAddToCart: () => onAddToCart(p),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProductColumn extends StatelessWidget {
  const _ProductColumn({
    required this.product,
    required this.adding,
    required this.busy,
    required this.onRemove,
    required this.onOpen,
    required this.onAddToCart,
  });

  final CompareProduct product;
  final bool adding;
  final bool busy;
  final VoidCallback onRemove;
  final VoidCallback onOpen;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final text = context.appText;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _ProductHeader._imageSize,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Semantics(
                    button: true,
                    label: context.tr(
                      'compare.openProduct',
                      namedArgs: {'name': product.name},
                    ),
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: onOpen,
                      borderRadius: AppRadii.smAll,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: CompareThumb(url: product.thumbnail),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: -8,
                  right: -10,
                  child: IconButton(
                    constraints: const BoxConstraints(
                      minWidth: AppSizes.minTouchTarget,
                      minHeight: AppSizes.minTouchTarget,
                    ),
                    padding: EdgeInsets.zero,
                    tooltip: context.tr(
                      'compare.removeItem',
                      namedArgs: {'name': product.name},
                    ),
                    onPressed: onRemove,
                    icon: Icon(
                      Icons.close_rounded,
                      size: AppSizes.iconSm,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 40 * MediaQuery.textScalerOf(context).scale(1),
            child: AppText(
              text: product.name,
              style: text.labelMedium,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
              maxLines: 2,
            ),
          ),
          SizedBox(
            height: 22 * MediaQuery.textScalerOf(context).scale(1),
            child: AppText(
              text: product.price > 0
                  ? formatPrice(product.price)
                  : context.tr('productList.contactToBuy'),
              style: text.labelMedium,
              fontWeight: FontWeight.w700,
              color: colors.price,
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 40,
            child: Tooltip(
              message: context.tr('productDetail.addToCart'),
              child: FilledButton(
                onPressed: busy || product.price <= 0 ? null : onAddToCart,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: colors.onAccent,
                  disabledBackgroundColor: colors.border,
                  disabledForegroundColor: colors.textMuted,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.padded,
                  shape: RoundedRectangleBorder(borderRadius: AppRadii.smAll),
                ),
                child: adding
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.onAccent,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_shopping_cart_outlined,
                            size: AppSizes.iconSm,
                            color: busy || product.price <= 0
                                ? colors.textMuted
                                : colors.onAccent,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              context.tr('compare.addToCart'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.labelMedium?.copyWith(
                                color: busy || product.price <= 0
                                    ? colors.textMuted
                                    : colors.onAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({
    required this.row,
    required this.columnWidth,
    required this.labelWidth,
    required this.tinted,
  });

  final CompareRow row;
  final double columnWidth;
  final double labelWidth;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final text = context.appText;
    return Container(
      color: tinted ? colors.infoBg : null,
      padding: const EdgeInsets.symmetric(
        horizontal: CompareScreen._hPadding,
        vertical: 8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: labelWidth,
            child: Row(
              children: [
                Flexible(
                  child: AppText(
                    text: row.label,
                    style: text.labelMedium,
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                    maxLines: 2,
                  ),
                ),
                if (tinted) ...[
                  const SizedBox(width: 6),
                  Semantics(
                    label: context.tr('compare.differs'),
                    child: Icon(
                      Icons.circle,
                      size: 8,
                      color: colors.info,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < row.values.length; i++)
                  Container(
                    width: columnWidth,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      border: i == 0
                          ? null
                          : Border(left: BorderSide(color: colors.border)),
                    ),
                    child: AppText(
                      text: row.values[i].isEmpty ? '-' : row.values[i],
                      style: text.bodySmall,
                      color: colors.textPrimary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompareSkeleton extends StatelessWidget {
  const _CompareSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    Widget block(double height) => Container(
      height: height,
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: AppRadii.smAll,
      ),
    );
    return Semantics(
      label: context.tr('compare.loading'),
      child: Skeletonizer(
        enabled: true,
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(CompareScreen._hPadding),
          children: [
            Row(
              children: [
                for (int i = 0; i < 2; i++) ...[
                  Expanded(
                    child: Column(
                      children: [
                        block(64),
                        const SizedBox(height: 8),
                        block(14),
                        const SizedBox(height: 6),
                        block(14),
                        const SizedBox(height: 8),
                        block(40),
                      ],
                    ),
                  ),
                  if (i == 0) const SizedBox(width: 12),
                ],
              ],
            ),
            const SizedBox(height: 20),
            for (int i = 0; i < 6; i++) ...[
              block(12),
              const SizedBox(height: 6),
              block(18),
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }
}
