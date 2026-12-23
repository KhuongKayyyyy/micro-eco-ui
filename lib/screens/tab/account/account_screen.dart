import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/account/app_feature_item.dart';
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/components/general/global_app_bar.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/screens/tab/account/account_screen_controller.dart';
import 'package:ecommerce_app/screens/tab/tab_controller.dart';
import 'package:flutter/material.dart' hide TabController;
import 'package:get/get.dart' hide Trans;

class AccountScreen extends BaseScreen<AccountScreenController> {
  const AccountScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context) {
    return GlobalAppBar(
      title: context.tr('account.title'),
      tabType: TabType.mentors,
    );
  }

  @override
  Widget buildBody(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _AccountHeader(controller: controller),
          const SizedBox(height: 8),
          AppFeatureItem(
            title: context.tr('account.myOrders'),
            icon: Icons.shopping_bag_outlined,
            onTap: () => controller.goToMyOrders(),
          ),
          _buildSectionDivider(),
          AppFeatureItem(
            title: context.tr('account.myDetails'),
            icon: Icons.person_outline,
            onTap: () => controller.goToMyDetail(),
          ),
          AppFeatureItem(
            title: context.tr('account.addressBook'),
            icon: Icons.location_on_outlined,
            onTap: () => controller.goToAddressBook(),
          ),
          AppFeatureItem(
            title: context.tr('account.changePassword'),
            icon: Icons.lock_outline,
            onTap: () => controller.goToChangePassword(),
          ),
          AppFeatureItem(
            title: context.tr('account.myReviews'),
            icon: Icons.reviews_outlined,
            onTap: () => controller.goToMyReviews(),
          ),
          AppFeatureItem(
            title: context.tr('account.paymentMethods'),
            icon: Icons.payment_outlined,
            onTap: () => controller.goToPaymentMethods(),
          ),
          AppFeatureItem(
            title: context.tr('account.notifications'),
            icon: Icons.notifications_outlined,
            onTap: () => controller.goToNotiSetting(),
            isLastItem: true,
          ),
          _buildSectionDivider(),
          AppFeatureItem(
            title: context.tr('account.helpCenter'),
            icon: Icons.help_outline,
            onTap: () => controller.goToHelpCenter(),
          ),
          AppFeatureItem(
            title: context.tr('account.faqs'),
            icon: Icons.help_center_outlined,
            isLastItem: true,
            onTap: () => controller.goToFaqs(),
          ),
          Obx(() {
            if (!controller.session.loggedIn.value) {
              return const SizedBox.shrink();
            }
            return Column(
              children: [
                _buildSectionDivider(),
                _buildLogOutSection(context),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSectionDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Divider(
        // ignore: deprecated_member_use
        color: Colors.grey.withOpacity(0.3),
        thickness: 5,
        height: 1,
      ),
    );
  }

  Widget _buildLogOutSection(BuildContext context) {
    final logoutRed = context.appColors.danger;
    return InkWell(
      onTap: () => controller.logout(),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Icon(Icons.logout, size: 24, color: logoutRed),
            const SizedBox(width: 16),
            Text(
              context.tr('account.logout'),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: logoutRed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountHeader extends StatelessWidget {
  const _AccountHeader({required this.controller});

  final AccountScreenController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.mdAll,
          border: Border.all(color: colors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Obx(
            () => controller.session.loggedIn.value
                ? _buildUser(context)
                : _buildGuest(context),
          ),
        ),
      ),
    );
  }

  Widget _buildGuest(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('account.guestTitle'),
          style: context.appText.titleMedium?.copyWith(
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          context.tr('account.guestSubtitle'),
          style: context.appText.bodyMedium?.copyWith(
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: controller.signIn,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, AppSizes.minTouchTarget),
                  backgroundColor: colors.accent,
                  foregroundColor: colors.onAccent,
                  shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
                ),
                child: Text(context.tr('signIn.login')),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: controller.register,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, AppSizes.minTouchTarget),
                  foregroundColor: colors.textPrimary,
                  side: BorderSide(color: colors.borderStrong),
                  shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
                ),
                child: Text(context.tr('signIn.signUp')),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUser(BuildContext context) {
    final colors = context.appColors;
    final profile = controller.profile.value;
    final failed = controller.profileFailed.value;

    if (profile == null) {
      return InkWell(
        onTap: failed ? controller.loadProfile : null,
        borderRadius: AppRadii.smAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
          child: Row(
            children: [
              _avatar(context, '?'),
              const SizedBox(width: 16),
              Expanded(
                child: failed
                    ? Text(
                        context.tr('account.profileLoadFailed'),
                        style: context.appText.bodyMedium?.copyWith(
                          color: colors.dangerText,
                        ),
                      )
                    : const LinearProgressIndicator(),
              ),
            ],
          ),
        ),
      );
    }

    final contact = [
      profile.email,
      if (profile.phone != null) profile.phone!,
    ].where((e) => e.isNotEmpty).toList();

    return Row(
      children: [
        _avatar(context, profile.initial, url: profile.avatarUrl),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.fullName.isEmpty ? profile.email : profile.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.appText.titleMedium?.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              for (final line in contact)
                Text(
                  line,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.appText.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _avatar(BuildContext context, String initial, {String? url}) {
    final colors = context.appColors;
    return Semantics(
      label: context.tr('account.avatarLabel'),
      child: CircleAvatar(
        radius: 28,
        backgroundColor: colors.accent,
        foregroundImage: url == null ? null : NetworkImage(url),
        onForegroundImageError: url == null ? null : (error, stack) {},
        child: Text(
          initial,
          style: context.appText.titleLarge?.copyWith(color: colors.onAccent),
        ),
      ),
    );
  }
}
