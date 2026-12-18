import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/auth/auth_widgets.dart';
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/components/general/global_app_bar.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/model/address/user_address_model.dart';
import 'package:ecommerce_app/screens/tab/account/address_book/address_book_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;

class AddressBookScreen extends BaseScreen<AddressBookScreenController> {
  const AddressBookScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context) {
    return GlobalAppBar(
      title: context.tr('addressBook.title'),
      isTitleCenter: true,
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    UserAddressModel address,
  ) async {
    final colors = context.appColors;
    final ok = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: colors.surface,
        title: Text(
          context.tr('addressBook.deleteTitle'),
          style: context.appText.titleLarge?.copyWith(
            color: colors.textPrimary,
          ),
        ),
        content: Text(
          context.tr(
            address.isDefault
                ? 'addressBook.deleteDefaultMessage'
                : 'addressBook.deleteMessage',
          ),
          style: context.appText.bodyMedium?.copyWith(
            color: colors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            style: TextButton.styleFrom(
              minimumSize: const Size(0, AppSizes.minTouchTarget),
              foregroundColor: colors.textPrimary,
            ),
            child: Text(context.tr('buttonAction.cancel')),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(
              minimumSize: const Size(0, AppSizes.minTouchTarget),
              foregroundColor: colors.dangerText,
            ),
            child: Text(context.tr('buttonAction.delete')),
          ),
        ],
      ),
    );
    if (ok == true) await controller.deleteAddress(address);
  }

  @override
  Widget buildBody(BuildContext context) {
    final colors = context.appColors;
    return Column(
      children: [
        Expanded(
          child: Obx(() {
            final loading = controller.isLoading.value;
            final failed = controller.loadFailed.value;
            final list = controller.addresses.toList();
            final busy = controller.busyId.value;

            if (loading && list.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (failed && list.isEmpty) {
              return _Message(
                text: context.tr('addressBook.loadFailed'),
                actionText: context.tr('common.retry'),
                onAction: controller.load,
              );
            }
            return RefreshIndicator(
              onRefresh: controller.refreshList,
              child: list.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 96),
                        _Message(text: context.tr('addressBook.noAddresses')),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      itemCount: list.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final address = list[index];
                        return _AddressCard(
                          address: address,
                          busy: busy == address.id,
                          disabled: busy != null,
                          onEdit: () => controller.editAddress(address),
                          onDelete: () => _confirmDelete(context, address),
                          onSetDefault: () => controller.setDefault(address),
                        );
                      },
                    ),
            );
          }),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            boxShadow: AppShadows.bar(colors.shadow),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: AuthSubmitButton(
              text: context.tr('addressBook.addAddress'),
              onPressed: controller.addAddress,
            ),
          ),
        ),
      ],
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.busy,
    required this.disabled,
    required this.onEdit,
    required this.onDelete,
    required this.onSetDefault,
  });

  final UserAddressModel address;
  final bool busy;
  final bool disabled;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSetDefault;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadii.mdAll,
        border: Border.all(
          color: address.isDefault ? colors.accent : colors.border,
          width: address.isDefault ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        address.recipientName,
                        style: context.appText.titleSmall?.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      if (address.phone.isNotEmpty)
                        Text(
                          address.phone,
                          style: context.appText.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: colors.border),
                          borderRadius: AppRadii.smAll,
                        ),
                        child: Text(
                          context.tr(address.type.labelKey),
                          style: context.appText.labelSmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      if (address.isDefault)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colors.infoBg,
                            borderRadius: AppRadii.smAll,
                          ),
                          child: Text(
                            context.tr('addressBook.defaultBadge'),
                            style: context.appText.labelSmall?.copyWith(
                              color: colors.info,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: context.tr('addressBook.edit'),
                  onPressed: disabled ? null : onEdit,
                  icon: Icon(
                    Icons.edit_outlined,
                    size: AppSizes.iconMd,
                    color: colors.textPrimary,
                  ),
                ),
                IconButton(
                  tooltip: context.tr('addressBook.delete'),
                  onPressed: disabled ? null : onDelete,
                  icon: Icon(
                    Icons.delete_outline,
                    size: AppSizes.iconMd,
                    color: colors.dangerText,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                address.fullAddress,
                style: context.appText.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            if (!address.isDefault)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: busy
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: AppSizes.iconMd,
                          height: AppSizes.iconMd,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        ),
                      )
                    : TextButton(
                        onPressed: disabled ? null : onSetDefault,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, AppSizes.minTouchTarget),
                          foregroundColor: colors.accent,
                          padding: const EdgeInsets.symmetric(horizontal: 0),
                        ),
                        child: Text(context.tr('addressBook.setDefault')),
                      ),
              )
            else
              const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.actionText, this.onAction});

  final String text;
  final String? actionText;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_off_outlined,
              size: 48,
              color: colors.textMuted,
            ),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: context.appText.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onAction,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, AppSizes.minTouchTarget),
                  foregroundColor: colors.textPrimary,
                  side: BorderSide(color: colors.borderStrong),
                  shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
                ),
                child: Text(actionText!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
