import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/common/utils/form_validators.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/address_service.dart';
import 'package:ecommerce_app/model/address/user_address_model.dart';
import 'package:ecommerce_app/model/address_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Add / edit form for a saved address. Argument: an optional
/// [UserAddressModel] (edit mode). The form saves on the backend itself
/// (`POST` or `PUT users/me/addresses`) and closes with the saved model, so
/// callers (Address Book, checkout picker) only reload and select it.
///
/// Picker mapping: province -> `city`, ward -> `ward`, `district` = ''
/// (Vietnam removed the district level). The address type (HOME / OFFICE /
/// OTHER) is sent as `type`.
class AddAddressScreenController extends GetxController {
  final fullNameController = TextEditingController();
  final phoneController = TextEditingController();
  final detailAddressController = TextEditingController();

  final RxBool isDefaultAddress = false.obs;
  final RxBool isSaving = false.obs;
  final Rx<AddressType> addressType = AddressType.home.obs;

  final RxString province = ''.obs;
  final RxString district = ''.obs;
  final RxString ward = ''.obs;

  final RxnString nameError = RxnString();
  final RxnString phoneError = RxnString();
  final RxnString locationError = RxnString();
  final RxnString lineError = RxnString();

  UserAddressModel? _editing;

  bool get isEdit => _editing != null;

  /// True when editing the current default address; the backend cannot
  /// clear the flag (400), so the switch is locked on.
  bool get defaultLocked => _editing?.isDefault ?? false;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is UserAddressModel && args.id.isNotEmpty) {
      _editing = args;
      fullNameController.text = args.recipientName;
      phoneController.text = args.phone;
      detailAddressController.text = args.line1;
      province.value = args.city;
      district.value = args.district;
      ward.value = args.ward;
      isDefaultAddress.value = args.isDefault;
      addressType.value = args.type;
    }
  }

  String get locationSummary {
    final parts = <String>[
      if (province.value.isNotEmpty) province.value,
      if (district.value.isNotEmpty) district.value,
      if (ward.value.isNotEmpty) ward.value,
    ];
    return parts.join(', ');
  }

  bool get hasLocation => province.value.isNotEmpty && ward.value.isNotEmpty;

  void toggleDefault(bool value) {
    if (defaultLocked) return;
    isDefaultAddress.value = value;
  }

  void selectType(AddressType type) => addressType.value = type;

  void clearError(RxnString error) {
    if (error.value != null) error.value = null;
  }

  /// Opens the picker. Passes [locationSummary] as `address` so the picker
  /// can restore state.
  Future<void> goToProvinceSelect() async {
    final summary = locationSummary;
    final result = await Get.toNamed(
      AppRoutes.provinceSelect,
      arguments: summary.isNotEmpty
          ? <String, dynamic>{'address': summary}
          : null,
    );
    if (result is! Map) return;
    final p = result['province'];
    final w = result['ward'];
    if (p is ProvinceModel && w is WardModel) {
      province.value = p.name;
      ward.value = w.name;
      district.value = '';
      locationError.value = null;
    }
  }

  bool _validate() {
    final phone = FormValidators.normalizePhone(phoneController.text);
    nameError.value = fullNameController.text.trim().isEmpty
        ? tr('auth.validation.nameRequired')
        : null;
    phoneError.value = phone.isEmpty
        ? tr('auth.validation.phoneRequired')
        : (FormValidators.vnPhonePattern.hasMatch(phone)
              ? null
              : tr('auth.validation.phoneInvalid'));
    locationError.value = hasLocation
        ? null
        : tr('addressBook.locationRequired');
    lineError.value = detailAddressController.text.trim().isEmpty
        ? tr('addressBook.streetRequired')
        : null;
    return nameError.value == null &&
        phoneError.value == null &&
        locationError.value == null &&
        lineError.value == null;
  }

  Future<void> onFinish() async {
    if (isSaving.value || !_validate()) return;
    isSaving.value = true;
    final draft = UserAddressModel(
      id: _editing?.id ?? '',
      recipientName: fullNameController.text.trim(),
      phone: FormValidators.normalizePhone(phoneController.text),
      line1: detailAddressController.text.trim(),
      ward: ward.value,
      district: district.value,
      city: province.value,
      isDefault: defaultLocked || isDefaultAddress.value,
      type: addressType.value,
    );
    try {
      final saved = isEdit
          ? await AddressService.updateMyAddress(draft)
          : await AddressService.addMyAddress(draft);
      Get.back(result: saved);
      SnackBarService.showSnackBar(
        tr(isEdit ? 'addressBook.updated' : 'addressBook.added'),
      );
    } catch (e) {
      SnackBarService.showSnackBar(AppException.from(e).message);
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    fullNameController.dispose();
    phoneController.dispose();
    detailAddressController.dispose();
    super.onClose();
  }
}
