import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/auth/auth_widgets.dart';
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/components/general/app_textfield.dart';
import 'package:ecommerce_app/components/general/global_app_bar.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/model/address/user_address_model.dart';
import 'package:ecommerce_app/screens/tab/account/address_book/add_address_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;

class AddAddressScreen extends BaseScreen<AddAddressScreenController> {
  const AddAddressScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context) {
    return GlobalAppBar(
      title: context.tr(
        controller.isEdit ? 'addressBook.editAddress' : 'addressBook.newAddress',
      ),
      isTitleCenter: true,
    );
  }

  @override
  Widget buildBody(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Obx(() {
              final saving = controller.isSaving.value;
              final type = controller.addressType.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthFieldLabel(context.tr('addressBook.recipientName')),
                  AppTextField(
                    hintText: context.tr('addressBook.fullNameHint'),
                    textController: controller.fullNameController,
                    keyBoardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    errorText: controller.nameError.value,
                    enabled: !saving,
                    onChanged: (_) => controller.clearError(controller.nameError),
                  ),
                  const SizedBox(height: 16),
                  AuthFieldLabel(context.tr('addressBook.phone')),
                  AppTextField(
                    hintText: context.tr('auth.signUp.phoneHint'),
                    textController: controller.phoneController,
                    keyBoardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    errorText: controller.phoneError.value,
                    enabled: !saving,
                    onChanged: (_) =>
                        controller.clearError(controller.phoneError),
                  ),
                  const SizedBox(height: 16),
                  AuthFieldLabel(context.tr('addressBook.locationLabel')),
                  _LocationField(
                    summary: controller.locationSummary,
                    error: controller.locationError.value,
                    enabled: !saving,
                    onTap: controller.goToProvinceSelect,
                  ),
                  const SizedBox(height: 16),
                  AuthFieldLabel(context.tr('addressBook.street')),
                  AppTextField(
                    hintText: context.tr('addressBook.detailAddressHint'),
                    textController: controller.detailAddressController,
                    keyBoardType: TextInputType.streetAddress,
                    textInputAction: TextInputAction.done,
                    errorText: controller.lineError.value,
                    enabled: !saving,
                    onChanged: (_) => controller.clearError(controller.lineError),
                  ),
                  const SizedBox(height: 16),
                  AuthFieldLabel(context.tr('addressBook.typeLabel')),
                  _TypeChips(
                    selected: type,
                    enabled: !saving,
                    onSelect: controller.selectType,
                  ),
                  const SizedBox(height: 16),
                  _DefaultSwitch(
                    value: controller.isDefaultAddress.value,
                    locked: controller.defaultLocked,
                    onChanged: saving ? null : controller.toggleDefault,
                  ),
                ],
              );
            }),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Obx(
            () => AuthSubmitButton(
              text: context.tr('addressBook.save'),
              loading: controller.isSaving.value,
              onPressed: controller.onFinish,
            ),
          ),
        ),
      ],
    );
  }
}

/// HOME / OFFICE / OTHER choice chips (48dp tap targets).
class _TypeChips extends StatelessWidget {
  const _TypeChips({
    required this.selected,
    required this.enabled,
    required this.onSelect,
  });

  final AddressType selected;
  final bool enabled;
  final ValueChanged<AddressType> onSelect;

  static IconData _icon(AddressType type) => switch (type) {
    AddressType.home => Icons.home_outlined,
    AddressType.office => Icons.business_outlined,
    AddressType.other => Icons.place_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final type in AddressType.values)
          ChoiceChip(
            avatar: Icon(
              _icon(type),
              size: AppSizes.iconSm,
              color: type == selected ? colors.accent : colors.textSecondary,
            ),
            label: Text(context.tr(type.labelKey)),
            selected: type == selected,
            onSelected: enabled ? (_) => onSelect(type) : null,
            showCheckmark: false,
            materialTapTargetSize: MaterialTapTargetSize.padded,
            backgroundColor: colors.surface,
            selectedColor: colors.surface,
            side: BorderSide(
              color: type == selected ? colors.accent : colors.border,
            ),
            labelStyle: context.appText.labelLarge?.copyWith(
              color: type == selected ? colors.accent : colors.textPrimary,
            ),
            shape: RoundedRectangleBorder(borderRadius: AppRadii.smAll),
          ),
      ],
    );
  }
}

class _LocationField extends StatelessWidget {
  const _LocationField({
    required this.summary,
    required this.error,
    required this.enabled,
    required this.onTap,
  });

  final String summary;
  final String? error;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final has = summary.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.smAll,
            side: BorderSide(color: error != null ? colors.danger : colors.border),
          ),
          child: InkWell(
            borderRadius: AppRadii.smAll,
            onTap: enabled ? onTap : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        has
                            ? summary
                            : context.tr('addressBook.locationPlaceholder'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.appText.bodyMedium?.copyWith(
                          color: has ? colors.textPrimary : colors.textMuted,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right, color: colors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: Text(
              error!,
              style: context.appText.bodySmall?.copyWith(color: colors.danger),
            ),
          ),
      ],
    );
  }
}

class _DefaultSwitch extends StatelessWidget {
  const _DefaultSwitch({
    required this.value,
    required this.locked,
    required this.onChanged,
  });

  final bool value;
  final bool locked;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.mdAll,
        side: BorderSide(color: colors.border),
      ),
      child: SwitchListTile.adaptive(
        shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
        title: Text(
          context.tr('addressBook.setAsDefault'),
          style: context.appText.titleSmall?.copyWith(
            color: colors.textPrimary,
          ),
        ),
        subtitle: locked
            ? Text(
                context.tr('addressBook.defaultLocked'),
                style: context.appText.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              )
            : null,
        value: value,
        activeTrackColor: colors.accent,
        activeThumbColor: colors.onAccent,
        onChanged: locked ? null : onChanged,
      ),
    );
  }
}
