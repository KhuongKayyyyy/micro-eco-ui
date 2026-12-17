import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/components/search/search_widgets.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/model/product/product_catergory.dart';
import 'package:ecommerce_app/screens/search/search_overlay_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:skeletonizer/skeletonizer.dart';

/// Full-screen search overlay (CellphoneS style). Opened from the Home and
/// Search tab search bars on the root navigator.
class SearchOverlayScreen extends GetView<SearchOverlayController> {
  const SearchOverlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(
          64 + MediaQuery.paddingOf(context).top,
        ),
        child: _SearchHeader(controller: controller),
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
          final hasQuery = controller.query.value.trim().isNotEmpty;
          return AnimatedSwitcher(
            duration: AppMotion.duration(context, AppMotion.fast),
            child: hasQuery
                ? _TypingBody(
                    key: const ValueKey('typing'),
                    controller: controller,
                  )
                : _IdleBody(key: const ValueKey('idle'), controller: controller),
          );
        }),
      ),
    );
  }
}

class _SearchHeader extends StatelessWidget {
  const _SearchHeader({required this.controller});

  final SearchOverlayController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      color: colors.accent,
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 8,
        bottom: 8,
        right: 12,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            tooltip: context.tr('common.back'),
            constraints: const BoxConstraints(
              minWidth: AppSizes.minTouchTarget,
              minHeight: AppSizes.minTouchTarget,
            ),
            icon: Icon(Icons.arrow_back_rounded, color: colors.onAccent),
          ),
          Expanded(
            child: Container(
              height: AppSizes.minTouchTarget,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadii.mdAll,
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  ExcludeSemantics(
                    child: Icon(
                      Icons.search_rounded,
                      size: AppSizes.iconMd,
                      color: colors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: controller.textController,
                      focusNode: controller.focusNode,
                      autofocus: true,
                      onChanged: controller.onChanged,
                      onSubmitted: (_) => controller.submit(),
                      textInputAction: TextInputAction.search,
                      style: context.appText.bodyLarge?.copyWith(
                        color: colors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: context.tr('home.searchHint'),
                        hintStyle: context.appText.bodyLarge?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                  ),
                  Obx(() {
                    final hasText = controller.query.value.isNotEmpty;
                    if (!hasText) return const SizedBox(width: 12);
                    return IconButton(
                      onPressed: controller.clearInput,
                      tooltip: context.tr('search.clearInput'),
                      constraints: const BoxConstraints(
                        minWidth: AppSizes.minTouchTarget,
                        minHeight: AppSizes.minTouchTarget,
                      ),
                      icon: Icon(
                        Icons.cancel_rounded,
                        size: AppSizes.iconSm,
                        color: colors.textMuted,
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: AppText(
                text: title,
                style: context.appText.titleMedium,
                color: context.appColors.textPrimary,
                maxLines: 1,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _ChipWrap extends StatelessWidget {
  const _ChipWrap({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Wrap(spacing: 8, runSpacing: 8, children: children),
    );
  }
}

/// 2-column category grid that grows with its content.
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.categories,
    required this.onTap,
    this.loading = false,
  });

  final List<ProductCategory> categories;
  final ValueChanged<ProductCategory> onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final items = loading
        ? List.generate(
            4,
            (i) => ProductCategory(id: '$i', name: 'Category name', image: ''),
          )
        : categories;
    return Skeletonizer(
      enabled: loading,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: items.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          mainAxisExtent: 60 + 20 * (textScale - 1),
        ),
        itemBuilder: (context, index) {
          final c = items[index];
          return SearchCategoryTile(
            name: c.name,
            image: c.image,
            onTap: () => onTap(c),
          );
        },
      ),
    );
  }
}

/// Empty input: recent searches, trending keywords, root categories.
class _IdleBody extends StatelessWidget {
  const _IdleBody({super.key, required this.controller});

  final SearchOverlayController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Obx(() {
          final recent = controller.recentSearches.toList();
          if (recent.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(
                title: context.tr('search.recentTitle'),
                trailing: TextButton(
                  onPressed: controller.clearRecent,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.accent,
                    minimumSize: const Size(
                      AppSizes.minTouchTarget,
                      AppSizes.minTouchTarget,
                    ),
                  ),
                  child: Text(context.tr('search.clearAll')),
                ),
              ),
              _ChipWrap(
                children: [
                  for (final k in recent)
                    KeywordChip(
                      label: k,
                      icon: Icons.history_rounded,
                      onTap: () => controller.submit(k),
                      onRemove: () => controller.removeRecent(k),
                      removeTooltip: context.tr(
                        'search.removeRecent',
                        namedArgs: {'keyword': k},
                      ),
                    ),
                ],
              ),
            ],
          );
        }),
        Obx(() {
          final loading = controller.isLoadingTrending.value;
          final items = controller.trending.toList();
          if (!loading && items.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(title: context.tr('search.trendingTitle')),
              Skeletonizer(
                enabled: loading,
                child: _ChipWrap(
                  children: [
                    for (final k in loading
                        ? const ['keyword one', 'keyword', 'keyword two']
                        : items)
                      KeywordChip(
                        label: k,
                        icon: Icons.trending_up_rounded,
                        onTap: () => controller.submit(k),
                      ),
                  ],
                ),
              ),
            ],
          );
        }),
        Obx(() {
          final loading = controller.isLoadingCategories.value;
          final roots = controller.rootCategories.toList();
          if (!loading && roots.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(title: context.tr('search.categoriesTitle')),
              _CategoryGrid(
                categories: roots,
                loading: loading,
                onTap: controller.openCategory,
              ),
            ],
          );
        }),
      ],
    );
  }
}

/// Typing: "Did you mean" chips, suggested categories, suggested products.
class _TypingBody extends StatelessWidget {
  const _TypingBody({super.key, required this.controller});

  final SearchOverlayController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Obx(() {
      final q = controller.query.value.trim();
      final loadingKeywords = controller.isLoadingKeywords.value;
      final loadingProducts = controller.isLoadingProducts.value;
      final failed = controller.productsFailed.value;
      final keywords = controller.keywordSuggestions.toList();
      final products = controller.productSuggestions.toList();
      // Reading allCategories/activeQuery keeps this Obx subscribed to them.
      controller.allCategories.length;
      controller.activeQuery.value;
      final categories = controller.suggestedCategories;

      final nothing =
          !loadingKeywords &&
          !loadingProducts &&
          !failed &&
          keywords.isEmpty &&
          products.isEmpty &&
          categories.isEmpty;

      return ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // Search the typed text as-is.
          ListTile(
            minTileHeight: AppSizes.minTouchTarget,
            leading: Icon(Icons.search_rounded, color: colors.textMuted),
            title: AppText(
              text: context.tr('search.searchFor', namedArgs: {'keyword': q}),
              style: context.appText.bodyMedium,
              color: colors.accent,
              maxLines: 2,
            ),
            onTap: () => controller.submit(q),
          ),
          if (nothing)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: AppText(
                text: context.tr('search.noSuggestions', namedArgs: {'keyword': q}),
                style: context.appText.bodyMedium,
                color: colors.textSecondary,
                maxLines: 3,
              ),
            ),
          if (loadingKeywords || keywords.isNotEmpty) ...[
            _SectionTitle(title: context.tr('search.didYouMean')),
            Skeletonizer(
              enabled: loadingKeywords,
              child: _ChipWrap(
                children: [
                  for (final k in loadingKeywords
                      ? const ['keyword one', 'keyword', 'keyword two']
                      : keywords)
                    KeywordChip(label: k, onTap: () => controller.submit(k)),
                ],
              ),
            ),
          ],
          if (categories.isNotEmpty) ...[
            _SectionTitle(title: context.tr('search.suggestedCategories')),
            _CategoryGrid(
              categories: categories,
              onTap: controller.openCategory,
            ),
          ],
          if (loadingProducts || products.isNotEmpty || failed) ...[
            _SectionTitle(title: context.tr('search.suggestedProducts')),
            if (failed)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: AppText(
                        text: context.tr('search.suggestError'),
                        style: context.appText.bodySmall,
                        color: colors.textSecondary,
                        maxLines: 2,
                      ),
                    ),
                    TextButton(
                      onPressed: controller.retrySuggestions,
                      style: TextButton.styleFrom(
                        foregroundColor: colors.accent,
                        minimumSize: const Size(
                          AppSizes.minTouchTarget,
                          AppSizes.minTouchTarget,
                        ),
                      ),
                      child: Text(context.tr('common.retry')),
                    ),
                  ],
                ),
              )
            else if (loadingProducts)
              Skeletonizer(
                enabled: true,
                child: Column(
                  children: [
                    for (var i = 0; i < 3; i++)
                      SuggestProductRow(
                        name: 'Product name placeholder text',
                        image: '',
                        price: 10000000,
                        onTap: () {},
                      ),
                  ],
                ),
              )
            else
              for (final p in products)
                SuggestProductRow(
                  name: p.name,
                  image: p.image,
                  price: p.price,
                  onTap: () => controller.openProduct(p.id),
                ),
          ],
        ],
      );
    });
  }
}
