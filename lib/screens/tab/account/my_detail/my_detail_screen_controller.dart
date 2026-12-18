import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/common/utils/form_validators.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/user_service.dart';
import 'package:ecommerce_app/model/auth/user_profile_model.dart';
import 'package:ecommerce_app/screens/tab/account/account_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// My Details: `GET/PUT users/me` (full name, phone; email read-only) and
/// `PATCH` / `DELETE users/me/avatar`. The backend has no date of birth or
/// gender, so those fields were removed.
class MyDetailScreenController extends GetxController {
  final RxBool isLoading = true.obs;
  final RxBool loadFailed = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isSavingAvatar = false.obs;
  final Rxn<UserProfileModel> profile = Rxn<UserProfileModel>();

  /// True when name/phone differ from the loaded profile.
  final RxBool hasChanges = false.obs;
  final RxnString nameError = RxnString();
  final RxnString phoneError = RxnString();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    nameController.addListener(_onEdited);
    phoneController.addListener(_onEdited);
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    loadFailed.value = false;
    try {
      _apply(await UserService.getMe());
    } catch (_) {
      loadFailed.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  void _apply(UserProfileModel value) {
    profile.value = value;
    nameController.text = value.fullName;
    emailController.text = value.email;
    phoneController.text = value.phone ?? '';
    nameError.value = null;
    phoneError.value = null;
    _onEdited();
    if (Get.isRegistered<AccountScreenController>()) {
      Get.find<AccountScreenController>().profile.value = value;
    }
  }

  void _onEdited() {
    final current = profile.value;
    if (current == null) {
      hasChanges.value = false;
      return;
    }
    hasChanges.value =
        nameController.text.trim() != current.fullName.trim() ||
        FormValidators.normalizePhone(phoneController.text) !=
            FormValidators.normalizePhone(current.phone ?? '');
  }

  void clearError(RxnString error) {
    if (error.value != null) error.value = null;
  }

  bool _validate() {
    final name = nameController.text.trim();
    final phone = FormValidators.normalizePhone(phoneController.text);
    nameError.value = name.isEmpty ? tr('auth.validation.nameRequired') : null;
    phoneError.value = phone.isEmpty
        ? tr('auth.validation.phoneRequired')
        : (FormValidators.vnPhonePattern.hasMatch(phone)
              ? null
              : tr('auth.validation.phoneInvalid'));
    return nameError.value == null && phoneError.value == null;
  }

  Future<void> save() async {
    if (isSaving.value || !hasChanges.value || !_validate()) return;
    isSaving.value = true;
    try {
      final updated = await UserService.updateMe(
        fullName: nameController.text,
        phone: FormValidators.normalizePhone(phoneController.text),
      );
      _apply(updated);
      SnackBarService.showSnackBar(tr('myDetail.saved'));
    } catch (e) {
      final error = AppException.from(e);
      nameError.value = error.fieldErrors['fullName'];
      phoneError.value = error.fieldErrors['phone'];
      SnackBarService.showSnackBar(error.message);
    } finally {
      isSaving.value = false;
    }
  }

  /// Returns an error key for [raw] or null when it is a valid http(s) URL.
  String? avatarUrlError(String raw) {
    if (raw.trim().isEmpty) return tr('myDetail.avatarUrlRequired');
    if (!FormValidators.isHttpUrl(raw)) return tr('myDetail.avatarUrlInvalid');
    return null;
  }

  /// Saves the avatar URL. Returns true on success so the sheet can close.
  Future<bool> saveAvatar(String url) async {
    if (isSavingAvatar.value || avatarUrlError(url) != null) return false;
    isSavingAvatar.value = true;
    try {
      _apply(await UserService.updateAvatar(url));
      SnackBarService.showSnackBar(tr('myDetail.avatarSaved'));
      return true;
    } catch (e) {
      SnackBarService.showSnackBar(AppException.from(e).message);
      return false;
    } finally {
      isSavingAvatar.value = false;
    }
  }

  void goToChangePassword() {
    Get.toNamed(AppRoutes.changePassword);
  }

  /// `DELETE users/me/avatar`. Returns true on success so the sheet can
  /// close.
  Future<bool> removeAvatar() async {
    if (isSavingAvatar.value) return false;
    isSavingAvatar.value = true;
    try {
      _apply(await UserService.removeAvatar());
      SnackBarService.showSnackBar(tr('myDetail.avatarRemoved'));
      return true;
    } catch (e) {
      SnackBarService.showSnackBar(AppException.from(e).message);
      return false;
    } finally {
      isSavingAvatar.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.onClose();
  }
}
