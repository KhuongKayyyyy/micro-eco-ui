import 'dart:developer';

import 'package:ecommerce_app/data/auth/auth_session.dart';
import 'package:ecommerce_app/data/service/cart_service.dart';
import 'package:ecommerce_app/screens/tab/cart/cart_screen_controller.dart';
import 'package:get/get.dart';

/// Moves the guest cart into the user cart on sign-in / sign-up.
///
/// A guest JWT has `sub=GUEST_<uuid>` and owns its own cart on
/// `/api/v1/cart`. After the auth call the backend merges that cart into the
/// user cart with `POST cart/merge-from-guest {guestId}` (USER token, lines
/// matched by SKU, quantities summed, guest cart deleted, idempotent).
///
/// Order matters: the guest id must be read BEFORE the auth call, because
/// `AuthSession.saveAuth` clears it when the user tokens are saved.
class CartMergeHelper {
  CartMergeHelper._();

  /// Runs [authCall] (login / register, which saves the user tokens) and then
  /// asks the backend to merge the guest cart. Merge problems never fail the
  /// auth call.
  static Future<T> runWithMerge<T>(Future<T> Function() authCall) async {
    final guestId = _currentGuestId();
    final result = await authCall();
    if (guestId != null) {
      try {
        await CartService.mergeFromGuest(guestId);
      } catch (e) {
        log('Could not merge the guest cart after sign-in: $e');
      }
    }
    if (Get.isRegistered<CartScreenController>()) {
      await Get.find<CartScreenController>().fetchCart();
    }
    return result;
  }

  static String? _currentGuestId() {
    if (!Get.isRegistered<AuthSession>()) return null;
    final session = Get.find<AuthSession>();
    if (!session.isGuest) return null;
    final id = (session.guestId ?? '').trim();
    return isGuestId(id) ? id : null;
  }

  /// The backend accepts only `GUEST_<something>`.
  static bool isGuestId(String id) =>
      id.startsWith('GUEST_') && id.length > 'GUEST_'.length;
}
