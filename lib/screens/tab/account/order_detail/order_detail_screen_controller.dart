import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/navigation_payload_store.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/address_service.dart';
import 'package:ecommerce_app/data/service/cart_service.dart';
import 'package:ecommerce_app/data/service/order_service.dart';
import 'package:ecommerce_app/model/address/user_address_model.dart';
import 'package:ecommerce_app/model/order/order.dart';
import 'package:ecommerce_app/screens/tab/account/my_order_screen/my_order_screen_controller.dart';
import 'package:ecommerce_app/screens/tab/tab_controller.dart';
import 'package:get/get.dart';

/// Order detail: loads `GET orders/{id}` and resolves the shipping address
/// from `users/me/addresses` (the order only stores the address id).
class OrderDetailScreenController extends GetxController {
  static const int _cartTabIndex = 3;

  String orderId = '';

  final Rxn<OrderDetail> order = Rxn<OrderDetail>();
  final Rxn<UserAddressModel> address = Rxn<UserAddressModel>();
  final RxBool isLoading = false.obs;
  final RxBool isActing = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    final direct = (Get.parameters['orderId'] ?? '').trim();
    if (direct.isNotEmpty) {
      orderId = direct;
    } else {
      final saved = Get.find<NavigationPayloadStore>().consume(
        AppRoutes.orderDetail,
      );
      orderId = (saved['orderId'] ?? '').trim();
    }
    load();
  }

  Future<void> load({bool silent = false}) async {
    if (orderId.isEmpty) {
      errorMessage.value = tr('order.errorMissingId');
      return;
    }
    if (!silent) isLoading.value = true;
    errorMessage.value = null;
    try {
      final detail = await OrderService.getOrderDetail(orderId);
      order.value = detail;
      await _loadAddress(detail.shippingAddressId);
    } catch (e) {
      final error = AppException.from(e);
      if (order.value == null) {
        errorMessage.value = error.message;
      } else {
        SnackBarService.showSnackBar(error.message);
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadAddress(String addressId) async {
    if (addressId.isEmpty) {
      address.value = null;
      return;
    }
    try {
      final list = await AddressService.getMyAddresses();
      address.value = list.firstWhereOrNull((a) => a.id == addressId);
    } catch (_) {
      // The card shows a fallback text when the address cannot be resolved.
      address.value = null;
    }
  }

  void _refreshList() {
    if (Get.isRegistered<MyOrderScreenController>()) {
      Get.find<MyOrderScreenController>().fetchOrders(silent: true);
    }
  }

  Future<void> cancelOrder() => _act(
    () => OrderService.cancel(orderId),
    tr('order.cancelSuccess'),
  );

  Future<void> confirmReceived() => _act(
    () => OrderService.confirmReceived(orderId),
    tr('order.confirmSuccess'),
  );

  Future<void> _act(Future<void> Function() action, String successText) async {
    if (isActing.value) return;
    isActing.value = true;
    try {
      await action();
      SnackBarService.showSnackBar(successText);
      await load(silent: true);
      _refreshList();
    } catch (e) {
      final error = AppException.from(e);
      SnackBarService.showSnackBar(error.message);
      // 409 INVALID_ORDER_STATE: the status changed elsewhere; show it.
      if (error.isInvalidOrderState) {
        await load(silent: true);
        _refreshList();
      }
    } finally {
      isActing.value = false;
    }
  }

  /// Adds every line of the order to the cart, then opens the Cart tab.
  Future<void> buyAgain() async {
    final current = order.value;
    if (current == null || isActing.value) return;
    isActing.value = true;
    var failed = 0;
    try {
      for (final item in current.items) {
        if (item.productId.isEmpty || item.sku.isEmpty) {
          failed++;
          continue;
        }
        try {
          await CartService.addItem(
            productId: item.productId,
            sku: item.sku,
            quantity: item.quantity,
          );
        } catch (_) {
          failed++;
        }
      }
    } finally {
      isActing.value = false;
    }
    if (failed == current.items.length) {
      SnackBarService.showSnackBar(tr('order.buyAgainFailed'));
      return;
    }
    SnackBarService.showSnackBar(
      failed == 0
          ? tr('order.buyAgainSuccess')
          : tr('order.buyAgainPartial', namedArgs: {'count': '$failed'}),
    );
    if (Get.isRegistered<TabScreenController>()) {
      Get.find<TabScreenController>().updatePage(_cartTabIndex);
    }
  }

  /// Opens the write-review screen for [item] (first item when null).
  Future<void> writeReview([OrderItem? item]) async {
    final current = order.value;
    if (current == null) return;
    final target =
        item ?? current.items.firstWhereOrNull((i) => i.productId.isNotEmpty);
    if (target == null || target.productId.isEmpty) {
      SnackBarService.showSnackBar(tr('review.errorMissingProduct'));
      return;
    }
    await Get.toNamed(
      AppRoutes.writeReview,
      arguments: {
        'productId': target.productId,
        'productName': target.productName,
        'orderId': current.id,
      },
    );
  }
}
