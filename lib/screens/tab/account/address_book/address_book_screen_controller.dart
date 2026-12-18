import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/address_service.dart';
import 'package:ecommerce_app/model/address/user_address_model.dart';
import 'package:get/get.dart';

/// Address Book: `users/me/addresses` CRUD. Default address first.
class AddressBookScreenController extends GetxController {
  final RxBool isLoading = true.obs;
  final RxBool loadFailed = false.obs;

  /// Id of the address being changed (set default / delete), for a
  /// per-card busy state.
  final RxnString busyId = RxnString();
  final RxList<UserAddressModel> addresses = <UserAddressModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) isLoading.value = true;
    loadFailed.value = false;
    try {
      addresses.assignAll(await AddressService.getMyAddresses());
    } catch (e) {
      if (silent) {
        SnackBarService.showSnackBar(AppException.from(e).message);
      } else {
        loadFailed.value = true;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshList() => load(silent: addresses.isNotEmpty);

  Future<void> addAddress() async {
    final saved = await Get.toNamed(AppRoutes.addAddress);
    if (saved is UserAddressModel) await load(silent: true);
  }

  Future<void> editAddress(UserAddressModel address) async {
    final saved = await Get.toNamed(AppRoutes.addAddress, arguments: address);
    if (saved is UserAddressModel) await load(silent: true);
  }

  Future<void> setDefault(UserAddressModel address) async {
    if (address.isDefault || busyId.value != null) return;
    busyId.value = address.id;
    try {
      await AddressService.updateMyAddress(
        UserAddressModel(
          id: address.id,
          recipientName: address.recipientName,
          phone: address.phone,
          line1: address.line1,
          ward: address.ward,
          district: address.district,
          city: address.city,
          isDefault: true,
        ),
      );
      await load(silent: true);
      SnackBarService.showSnackBar(tr('addressBook.defaultSet'));
    } catch (e) {
      SnackBarService.showSnackBar(AppException.from(e).message);
    } finally {
      busyId.value = null;
    }
  }

  /// Called after the user confirmed the delete dialog.
  Future<void> deleteAddress(UserAddressModel address) async {
    if (busyId.value != null) return;
    busyId.value = address.id;
    try {
      await AddressService.deleteMyAddress(address.id);
      // The backend promotes another address when the default is deleted,
      // so always reload.
      await load(silent: true);
      SnackBarService.showSnackBar(tr('addressBook.deleted'));
    } catch (e) {
      SnackBarService.showSnackBar(AppException.from(e).message);
    } finally {
      busyId.value = null;
    }
  }
}
