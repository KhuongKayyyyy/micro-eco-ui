import 'dart:developer';

import 'package:easy_localization/easy_localization.dart' show tr;
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/common/utils/app_navigator_utils.dart';
import 'package:ecommerce_app/common/utils/auth_guard.dart';
import 'package:ecommerce_app/components/dialog/log_out_dialog.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/auth/auth_session.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/auth_service.dart';
import 'package:ecommerce_app/model/auth/user_profile_model.dart';
import 'package:ecommerce_app/screens/tab/cart/cart_screen_controller.dart';
import 'package:ecommerce_app/screens/tab/tab_controller.dart';
import 'package:get/get.dart';

class AccountScreenController extends GetxController {
  static const int _accountTabIndex = 4;

  final RxInt currentIndex = 0.obs;
  final Rxn<UserProfileModel> profile = Rxn<UserProfileModel>();
  final RxBool profileLoading = false.obs;
  final RxBool profileFailed = false.obs;
  final RxBool loggingOut = false.obs;

  AuthSession get session => Get.find<AuthSession>();
  AuthService get _authService => Get.find<AuthService>();

  @override
  void onInit() {
    super.onInit();
    // Reload the profile when the user signs in and whenever the tab opens.
    ever<bool>(session.loggedIn, (isLoggedIn) {
      if (isLoggedIn) {
        loadProfile();
      } else {
        profile.value = null;
        profileFailed.value = false;
      }
    });
    if (Get.isRegistered<TabScreenController>()) {
      ever<int>(Get.find<TabScreenController>().currentIndex, (index) {
        if (index == _accountTabIndex && session.isLoggedIn) loadProfile();
      });
    }
    if (session.isLoggedIn) loadProfile();
  }

  Future<void> loadProfile() async {
    if (profileLoading.value || !session.isLoggedIn) return;
    profileLoading.value = true;
    profileFailed.value = false;
    try {
      profile.value = await _authService.getMe();
    } catch (e) {
      log('Load profile failed: ${AppException.from(e).code}');
      profileFailed.value = true;
    } finally {
      profileLoading.value = false;
    }
  }

  Future<void> signIn() async {
    await requireLogin();
  }

  void register() {
    Get.toNamed(AppRoutes.signUp, arguments: {'fromGuard': true});
  }

  Future<void> goToMyDetail() async {
    if (!await requireLogin()) return;
    AppNavigatorUtils.goToScreen(Get.context!, AppRoutes.myDetail);
  }

  Future<void> logout() async {
    if (loggingOut.value) return;
    final confirmed = await Get.dialog<bool>(const LogOutDialog());
    if (confirmed != true) return;

    loggingOut.value = true;
    try {
      await _authService.logout();
      await session.clear();
      try {
        await session.ensureSession();
      } catch (_) {
        // Offline: the interceptor requests a guest token on the next call.
      }
      if (Get.isRegistered<CartScreenController>()) {
        // The new guest session starts with an empty cart.
        Get.find<CartScreenController>().fetchCart();
      }
      if (Get.isRegistered<TabScreenController>()) {
        Get.find<TabScreenController>().updatePage(0);
      }
    } catch (e) {
      SnackBarService.showSnackBar(AppException.from(e).message);
    } finally {
      loggingOut.value = false;
    }
  }

  void goToNotiSetting() {
    AppNavigatorUtils.goToScreen(Get.context!, AppRoutes.notiSetting);
  }

  void goToHelpCenter() {
    AppNavigatorUtils.goToScreen(Get.context!, AppRoutes.helpCenter);
  }

  void goToFaqs() {
    AppNavigatorUtils.goToScreen(Get.context!, AppRoutes.faqs);
  }

  Future<void> goToMyOrders() async {
    if (!await requireLogin()) return;
    AppNavigatorUtils.goToScreen(Get.context!, AppRoutes.myOrders);
  }

  Future<void> goToAddressBook() async {
    if (!await requireLogin()) return;
    Get.toNamed(AppRoutes.addressBook, id: null);
  }

  Future<void> goToChangePassword() async {
    if (!await requireLogin()) return;
    Get.toNamed(AppRoutes.changePassword);
  }

  // The backend has no "reviews by current user" endpoint yet
  // (only GET /api/v1/products/{productId}/reviews), so there is no list
  // to open. Tell the user instead of ignoring the tap.
  Future<void> goToMyReviews() async {
    if (!await requireLogin()) return;
    SnackBarService.showSnackBar(tr('account.myReviewsComingSoon'));
  }

  // Still mock screens (not part of the backend plan).
  Future<void> goToPaymentMethods() async {
    if (!await requireLogin()) return;
    Get.toNamed(AppRoutes.paymentMethods, id: null);
  }
}
