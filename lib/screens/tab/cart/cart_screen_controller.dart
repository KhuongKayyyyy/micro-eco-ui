import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/common/utils/auth_guard.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/auth/auth_session.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/cart_service.dart';
import 'package:ecommerce_app/model/cart/cart_model.dart';
import 'package:ecommerce_app/screens/tab/tab_controller.dart';
import 'package:flutter/widgets.dart' show TextEditingController;
import 'package:get/get.dart';

/// State of the Cart tab. Every server call (fetch and writes) runs through
/// one queue so responses are applied in order and a late response never
/// overwrites a newer optimistic state.
class CartScreenController extends GetxController {
  /// True while the cart is loading and there is nothing to show yet.
  final isLoading = true.obs;
  final cart = Rxn<CartModel>();
  final errorMessage = RxnString();

  final isApplyingVoucher = false.obs;
  final voucherError = RxnString();
  final voucherInput = TextEditingController();

  int _pendingOps = 0;
  Future<void> _queue = Future<void>.value();

  Worker? _authWorker;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<AuthSession>()) {
      // Sign-in, sign-up, logout and an expired session switch the cart owner.
      _authWorker = ever<bool>(Get.find<AuthSession>().loggedIn, (_) {
        cart.value = null;
        errorMessage.value = null;
        voucherError.value = null;
        fetchCart();
      });
    }
    fetchCart();
  }

  @override
  void onClose() {
    _authWorker?.dispose();
    voucherInput.dispose();
    super.onClose();
  }

  /// Number on the Cart tab badge (0 when empty or in error).
  int get itemCount =>
      errorMessage.value != null ? 0 : (cart.value?.totalItems ?? 0);

  Future<void> _enqueue(Future<void> Function() job) {
    _pendingOps++;
    final next = _queue.then((_) async {
      try {
        await job();
      } finally {
        if (_pendingOps == 1) isLoading.value = false;
        _pendingOps--;
      }
    });
    _queue = next.catchError((_) {});
    return next;
  }

  /// Loads the cart. [silent] keeps the current rows on screen (no skeleton,
  /// errors ignored) and is used when the tab is opened again.
  Future<void> fetchCart({bool silent = false}) {
    if (!silent || cart.value == null) isLoading.value = true;
    return _enqueue(() async {
      try {
        final result = await CartService.getCart();
        if (_pendingOps == 1) {
          cart.value = result;
          errorMessage.value = null;
        }
      } catch (e) {
        final keepCurrent = silent && cart.value != null;
        if (_pendingOps == 1 && !keepCurrent) {
          errorMessage.value = AppException.from(e).message;
        }
      }
    });
  }

  /// Called when the Cart tab becomes visible.
  Future<void> refreshOnTabOpen() => fetchCart(silent: true);

  /// Runs a write. [optimistic] changes the UI at once; when [request] fails
  /// the cart goes back to the server state. Returns the failure, or null.
  Future<AppException?> _mutate({
    CartModel Function(CartModel)? optimistic,
    required Future<CartModel> Function() request,
    bool resyncVoucher = true,
  }) async {
    final before = cart.value;
    if (optimistic != null && before != null) cart.value = optimistic(before);

    AppException? failure;
    await _enqueue(() async {
      try {
        var result = await request();
        // The backend keeps the discount computed when the voucher was
        // applied, so re-apply it to follow selection / quantity changes.
        if (resyncVoucher && _pendingOps == 1 && result.voucherCode != null) {
          try {
            result = await CartService.applyVoucher(result.voucherCode!);
          } catch (_) {
            // Keep the cart as returned by the write.
          }
        }
        if (_pendingOps == 1) {
          cart.value = result;
          errorMessage.value = null;
        }
      } catch (e) {
        failure = AppException.from(e);
        if (_pendingOps == 1 && before != null) {
          try {
            cart.value = await CartService.getCart();
          } catch (_) {
            cart.value = before;
          }
        }
      }
    });
    return failure;
  }

  CartModel _replaceItem(CartModel c, CartItemModel updated) => c.withItems([
    for (final item in c.items) item.itemId == updated.itemId ? updated : item,
  ]);

  /// Adds one SKU (used by the product page, "buy again" and undo).
  /// Returns null on success or the failure to show.
  Future<AppException?> addToCart({
    required String productId,
    required String sku,
    int quantity = 1,
  }) {
    return _mutate(
      request: () => CartService.addItem(
        productId: productId,
        sku: sku,
        quantity: quantity,
      ),
    );
  }

  Future<void> updateQuantity(CartItemModel item, int quantity) async {
    if (quantity < 1 || quantity == item.quantity) return;
    final error = await _mutate(
      optimistic: (c) => _replaceItem(c, item.copyWith(quantity: quantity)),
      request: () => CartService.updateItem(item.itemId, quantity: quantity),
    );
    if (error != null) SnackBarService.showSnackBar(error.message);
  }

  Future<void> toggleSelect(CartItemModel item) async {
    if (item.soldOut) return;
    final error = await _setSelected(item, !item.selected);
    if (error != null) SnackBarService.showSnackBar(error.message);
  }

  Future<void> toggleSelectAll() async {
    final current = cart.value;
    if (current == null || current.isEmpty) return;
    final target = !current.allSelected;
    final changes = <Future<AppException?>>[];
    for (final item in current.items) {
      final want = item.soldOut ? false : target;
      if (item.selected != want) changes.add(_setSelected(item, want));
    }
    final results = await Future.wait(changes);
    final error = results.whereType<AppException>().firstOrNull;
    if (error != null) SnackBarService.showSnackBar(error.message);
  }

  Future<AppException?> _setSelected(CartItemModel item, bool selected) {
    return _mutate(
      optimistic: (c) => _replaceItem(c, item.copyWith(selected: selected)),
      request: () => CartService.updateItem(
        item.itemId,
        quantity: item.quantity,
        selected: selected,
      ),
    );
  }

  /// Removes a row and offers an undo that adds the same SKU back.
  Future<void> removeItem(CartItemModel item) async {
    final error = await _mutate(
      optimistic: (c) => c.withItems([
        for (final e in c.items)
          if (e.itemId != item.itemId) e,
      ]),
      request: () async {
        await CartService.removeItem(item.itemId);
        return CartService.getCart();
      },
    );
    if (error != null) {
      SnackBarService.showSnackBar(error.message);
      return;
    }
    SnackBarService.showSnackBar(
      tr('cart.itemRemoved'),
      actionLabel: tr('cart.undo'),
      onAction: () async {
        final undoError = await addToCart(
          productId: item.productId,
          sku: item.sku,
          quantity: item.quantity,
        );
        if (undoError != null) SnackBarService.showSnackBar(undoError.message);
      },
    );
  }

  Future<void> applyVoucher() async {
    if (isApplyingVoucher.value) return;
    final code = voucherInput.text.trim();
    if (code.isEmpty) {
      voucherError.value = tr('cart.voucherRequired');
      return;
    }
    isApplyingVoucher.value = true;
    voucherError.value = null;
    final error = await _mutate(
      request: () => CartService.applyVoucher(code),
      resyncVoucher: false,
    );
    isApplyingVoucher.value = false;
    if (error == null) {
      voucherInput.clear();
    } else {
      voucherError.value = _voucherMessage(error);
    }
  }

  Future<void> removeVoucher() async {
    voucherError.value = null;
    final error = await _mutate(
      optimistic: (c) => c.withoutVoucher(),
      request: () async {
        await CartService.removeVoucher();
        return CartService.getCart();
      },
      resyncVoucher: false,
    );
    if (error != null) SnackBarService.showSnackBar(error.message);
  }

  /// The backend rejects unknown codes with a 400 that its error handler turns
  /// into a 500 (`ResponseStatusException`), so both mean "invalid code".
  String _voucherMessage(AppException error) {
    if (error.isNetwork) return error.message;
    if (error.status == 400 || error.status == 500) {
      return tr('cart.voucherInvalid');
    }
    return error.message;
  }

  /// "Buy now": asks for sign-in, then opens checkout (root navigator) for
  /// the ticked rows. The checkout reads them from `cart/preview-checkout`.
  Future<void> checkout() async {
    final current = cart.value;
    if (current == null || current.selectedItems.isEmpty) return;
    if (!await requireLogin()) return;
    // Signing in merges the guest cart; wait for the reload to finish.
    await _queue;
    if ((cart.value?.selectedItems ?? const []).isEmpty) return;
    await Get.toNamed(AppRoutes.checkout);
  }

  /// Empty state action: go to the Home tab.
  void continueShopping() {
    if (Get.isRegistered<TabScreenController>()) {
      Get.find<TabScreenController>().updatePage(0);
    }
  }
}
