import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/model/address/user_address_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Bottom sheet with the saved addresses as a radio list and an
/// "Add new address" action. Reads observables from the caller so the list
/// updates after an address is added.
class AddressPickerSheet extends StatelessWidget {
  const AddressPickerSheet({
    super.key,
    required this.addresses,
    required this.selectedId,
    required this.isBusy,
    required this.onSelect,
    required this.onAddNew,
  });

  final RxList<UserAddressModel> addresses;
  final RxnString selectedId;
  final RxBool isBusy;
  final ValueChanged<UserAddressModel> onSelect;
  final VoidCallback onAddNew;

  static Future<void> show({
    required RxList<UserAddressModel> addresses,
    required RxnString selectedId,
    required RxBool isBusy,
    required ValueChanged<UserAddressModel> onSelect,
    required VoidCallback onAddNew,
  }) {
    return Get.bottomSheet<void>(
      AddressPickerSheet(
        addresses: addresses,
        selectedId: selectedId,
        isBusy: isBusy,
        onSelect: onSelect,
        onAddNew: onAddNew,
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.75;
    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadii.sheetTop,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      tr('checkout.chooseAddress'),
                      style: context.appText.titleLarge?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: tr('checkout.close'),
                    onPressed: () => Get.back(),
                    icon: Icon(Icons.close, color: colors.textPrimary),
                  ),
                ],
              ),
            ),
            Flexible(
              child: Obx(() {
                final list = addresses.toList();
                final current = selectedId.value;
                final busy = isBusy.value;
                if (list.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: busy
                        ? const Center(child: CircularProgressIndicator())
                        : Text(
                            tr('checkout.noAddresses'),
                            textAlign: TextAlign.center,
                            style: context.appText.bodyMedium?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  itemCount: list.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final address = list[index];
                    return _AddressTile(
                      address: address,
                      selected: address.id == current,
                      onTap: () {
                        onSelect(address);
                        Get.back();
                      },
                    );
                  },
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Obx(
                () => OutlinedButton.icon(
                  onPressed: isBusy.value ? null : onAddNew,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(AppSizes.minTouchTarget),
                    foregroundColor: colors.textPrimary,
                    side: BorderSide(color: colors.borderStrong),
                    shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
                  ),
                  icon: const Icon(Icons.add, size: AppSizes.iconMd),
                  label: Text(
                    tr('checkout.addNewAddress'),
                    style: context.appText.labelLarge?.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressTile extends StatelessWidget {
  const _AddressTile({
    required this.address,
    required this.selected,
    required this.onTap,
  });

  final UserAddressModel address;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.mdAll,
          side: BorderSide(
            color: selected ? colors.accent : colors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: AppRadii.mdAll,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: AppSizes.iconMd,
                  color: selected ? colors.accent : colors.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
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
                                color: colors.textMuted,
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
                                tr('addressBook.defaultBadge'),
                                style: context.appText.labelSmall?.copyWith(
                                  color: colors.info,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        address.fullAddress,
                        style: context.appText.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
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
