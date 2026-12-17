import 'dart:developer';

import 'package:ecommerce_app/data/auth/auth_session.dart';
import 'package:ecommerce_app/data/service/cart_service.dart';
import 'package:ecommerce_app/model/cart/cart_model.dart';
import 'package:ecommerce_app/screens/tab/cart/cart_screen_controller.dart';
import 'package:get/get.dart';

/// Moves the guest cart into the user cart on sign-in / sign-up.
///
/// A guest JWT (`sub=GUEST_<uuid>`) owns its own cart on `/api/v1/cart`, and
/// the backend `guest-cart/merge-to-user` works on a different cart
/// (`cartToken`), so the merge is done client side.
///
/// Order matters: the guest items must be read while the guest token is still
/// the active one, i.e. BEFORE the auth call saves the user tokens
/// (`AuthSession.saveAuth` replaces them).
class CartMergeHelper {
  CartMergeHelper._();

  /// Runs [authCall] (login / register, which saves the user tokens) and then
  /// re-adds the guest items to the user cart. Merge problems never fail the
  /// auth call.
  static Future<T> runWithMerge<T>(Future<T> Function() authCall) async {
    final guestItems = await _readGuestItems();
    final result = await authCall();
    await _addToUserCart(guestItems);
    if (Get.isRegistered<CartScreenController>()) {
      await Get.find<CartScreenController>().fetchCart();
    }
    return result;
  }

  static Future<List<CartItemModel>> _readGuestItems() async {
    final session = Get.find<AuthSession>();
    if (!session.isGuest) return const [];
    try {
      final cart = await CartService.getCart();
      return cart.items.where((e) => !e.soldOut).toList();
    } catch (e) {
      log('Could not read the guest cart before sign-in: $e');
      return const [];
    }
  }

  static Future<void> _addToUserCart(List<CartItemModel> items) async {
    for (final item in items) {
      try {
        await CartService.addItem(
          productId: item.productId,
          sku: item.sku,
          quantity: item.quantity,
        );
      } catch (e) {
        log('Could not merge guest cart item ${item.sku}: $e');
      }
    }
  }
}
