import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/components/general/empty_state.dart';
import 'package:ecommerce_app/components/order/order_component.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/screens/tab/account/my_order_screen/my_order_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

class MyOrderScreen extends BaseScreen<MyOrderScreenController> {
  const MyOrderScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context) {
    final colors = context.appColors;
    return AppBar(
      backgroundColor: colors.surface,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: Navigator.of(context).canPop()
          ? IconButton(
              tooltip: tr('common.back'),
              onPressed: () => Navigator.of(context).maybePop(),
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: colors.textPrimary,
              ),
            )
          : null,
      title: Text(
        tr('myOrders.title'),
        style: context.appText.headlineSmall?.copyWith(
          color: colors.textPrimary,
        ),
      ),
    );
  }

  @override
  Widget buildBody(BuildContext context) {
    final colors = context.appColors;
    return Column(
      children: [
        Divider(color: colors.border, thickness: 1, height: 1),
        SizedBox(
          height: 64,
          child: Obx(() => _buildTabs(context)),
        ),
        Expanded(
          child: Obx(() {
            final loading = controller.isLoading.value;
            final error = controller.errorMessage.value;
            final tab = controller.selectedTab.value;
            final visible = controller.visibleOrders;

            if (loading && controller.orders.isEmpty) {
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: 4,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, __) => const _OrderSkeletonCard(),
              );
            }
            if (error != null) {
              return EmptyState(
                icon: Icons.cloud_off_rounded,
                title: tr('order.errorLoad'),
                message: error,
                actionLabel: tr('common.retry'),
                onAction: controller.fetchOrders,
              );
            }

            return RefreshIndicator(
              onRefresh: () => controller.fetchOrders(silent: true),
              child: visible.isEmpty
                  ? LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: constraints.maxHeight,
                          child: EmptyState(
                            icon: Icons.receipt_long_outlined,
                            title: tab == 0
                                ? tr('order.emptyAll')
                                : tr('order.emptyTab', namedArgs: {
                                    'tab': tr(
                                      MyOrderScreenController
                                          .tabs[tab]
                                          .labelKey,
                                    ),
                                  }),
                            message: tr('order.emptyHint'),
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: visible.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final order = visible[index];
                        return OrderCard(
                          order: order,
                          onTap: () => controller.openDetail(order),
                        );
                      },
                    ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildTabs(BuildContext context) {
    final colors = context.appColors;
    final selected = controller.selectedTab.value;
    final hasData = controller.orders.isNotEmpty;
    const tabs = MyOrderScreenController.tabs;
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      scrollDirection: Axis.horizontal,
      itemCount: tabs.length,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (context, index) {
        final isSelected = selected == index;
        final count = hasData ? controller.countFor(index) : 0;
        final label = tr(tabs[index].labelKey);
        return Semantics(
          selected: isSelected,
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => controller.onChangeTab(index),
            child: AnimatedContainer(
              duration: AppMotion.duration(context, AppMotion.fast),
              curve: AppMotion.curve,
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTouchTarget,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? colors.accent : colors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isSelected ? colors.accent : colors.border,
                ),
              ),
              child: Text(
                count > 0 ? '$label ($count)' : label,
                style: context.appText.labelLarge?.copyWith(
                  color: isSelected ? colors.onAccent : colors.textPrimary,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OrderSkeletonCard extends StatelessWidget {
  const _OrderSkeletonCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Skeletonizer(
      enabled: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.mdAll,
          border: Border.all(color: colors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(height: 18, width: 150, color: colors.surfaceMuted),
                const Spacer(),
                Container(height: 22, width: 86, color: colors.surfaceMuted),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(height: 14, width: 110, color: colors.surfaceMuted),
                const Spacer(),
                Container(height: 18, width: 90, color: colors.surfaceMuted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
