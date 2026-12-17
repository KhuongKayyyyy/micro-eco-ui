import 'package:easy_localization/easy_localization.dart'
    hide StringTranslateExtension;
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/screens/tab/cart/cart_screen_controller.dart';
import 'package:ecommerce_app/screens/tab/tab_controller.dart';
import 'package:flutter/material.dart' hide TabController;
import 'package:get/get.dart' hide Trans;

class TabScreen extends BaseScreen<TabScreenController> {
  const TabScreen({super.key});

  static const int _cartIndex = 3;

  /// Screen body.
  @override
  Widget buildBody(BuildContext context) {
    return Obx(
      () => IndexedStack(
        index: viewModel.currentIndex.value,
        children: [for (final navigator in viewModel.tabNavigators) navigator],
      ),
    );
  }

  /// Cart icon with a count badge. The badge scales in when the count changes
  /// (unless reduced motion is on) and the count is part of the tab's
  /// semantics label.
  Widget _cartIcon(BuildContext context, IconData icon) {
    if (!Get.isRegistered<CartScreenController>()) return Icon(icon);
    final count = Get.find<CartScreenController>().itemCount;
    return Badge(
      isLabelVisible: count > 0,
      label: TweenAnimationBuilder<double>(
        key: ValueKey(count),
        tween: Tween(begin: AppMotion.reduced(context) ? 1 : 0.6, end: 1),
        duration: AppMotion.duration(context, AppMotion.fast),
        curve: AppMotion.curve,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Text(count > 99 ? '99+' : '$count'),
      ),
      child: Icon(icon),
    );
  }

  Widget _tabIcon(BuildContext context, int index, Widget icon) {
    return AnimatedScale(
      scale: viewModel.currentIndex.value == index ? 1.12 : 1.0,
      duration: AppMotion.duration(context, AppMotion.fast),
      curve: AppMotion.curve,
      child: icon,
    );
  }

  BottomNavigationBarItem _item(
    BuildContext context, {
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String labelKey,
  }) {
    final isCart = index == _cartIndex;
    final count = isCart && Get.isRegistered<CartScreenController>()
        ? Get.find<CartScreenController>().itemCount
        : 0;
    final label = context.tr(labelKey);
    return BottomNavigationBarItem(
      icon: _tabIcon(
        context,
        index,
        isCart ? _cartIcon(context, icon) : Icon(icon),
      ),
      activeIcon: _tabIcon(
        context,
        index,
        isCart ? _cartIcon(context, activeIcon) : Icon(activeIcon),
      ),
      label: label,
      tooltip: count > 0
          ? context.tr('menu.cartWithCount', namedArgs: {'count': '$count'})
          : label,
    );
  }

  /// Bottom navigation bar.
  @override
  Widget buildBottomNavigationBar(BuildContext context) {
    final colors = context.appColors;
    final labelStyle = context.appText.labelMedium?.copyWith(
      fontWeight: FontWeight.w500,
    );
    return Obx(
      () => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Divider(height: 1, thickness: 1, color: colors.border),
          BottomNavigationBar(
            currentIndex: viewModel.currentIndex.value,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            type: BottomNavigationBarType.fixed,
            enableFeedback: false,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            selectedItemColor: colors.textPrimary,
            unselectedItemColor: colors.textMuted,
            selectedLabelStyle: labelStyle,
            unselectedLabelStyle: labelStyle,
            onTap: (index) {
              viewModel.updatePage(index);
            },
            items: [
              _item(
                context,
                index: 0,
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                labelKey: 'menu.home',
              ),
              _item(
                context,
                index: 1,
                icon: Icons.search_outlined,
                activeIcon: Icons.search,
                labelKey: 'menu.search',
              ),
              _item(
                context,
                index: 2,
                icon: Icons.favorite_border_outlined,
                activeIcon: Icons.favorite,
                labelKey: 'menu.favorite',
              ),
              _item(
                context,
                index: _cartIndex,
                icon: Icons.shopping_cart_outlined,
                activeIcon: Icons.shopping_cart,
                labelKey: 'menu.cart',
              ),
              _item(
                context,
                index: 4,
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                labelKey: 'menu.account',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
