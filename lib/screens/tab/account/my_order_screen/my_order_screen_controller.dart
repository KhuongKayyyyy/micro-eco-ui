import 'package:ecommerce_app/common/utils/app_navigator_utils.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/order_service.dart';
import 'package:ecommerce_app/model/order/order.dart';
import 'package:get/get.dart';

/// One status tab of My Orders: a translation key and the backend statuses
/// it contains (empty = all).
class OrderTab {
  const OrderTab(this.labelKey, this.statuses);

  final String labelKey;
  final List<String> statuses;

  bool matches(String status) => statuses.isEmpty || statuses.contains(status);
}

class MyOrderScreenController extends GetxController {
  static const List<OrderTab> tabs = [
    OrderTab('order.tabAll', []),
    OrderTab('order.tabPendingPayment', [OrderStatus.pendingPayment]),
    OrderTab('order.tabProcessing', [OrderStatus.paid, OrderStatus.packing]),
    OrderTab('order.tabShipping', [OrderStatus.shipping]),
    OrderTab('order.tabDelivered', [OrderStatus.delivered]),
    OrderTab('order.tabCancelled', [OrderStatus.canceled]),
    OrderTab('order.tabRefund', [
      OrderStatus.refundPending,
      OrderStatus.refunded,
    ]),
  ];

  final RxInt selectedTab = 0.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  final RxList<OrderSummary> orders = <OrderSummary>[].obs;

  List<OrderSummary> get visibleOrders {
    final tab = tabs[selectedTab.value];
    return orders.where((o) => tab.matches(o.status)).toList();
  }

  int countFor(int tabIndex) =>
      orders.where((o) => tabs[tabIndex].matches(o.status)).length;

  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  /// Loads the list. [silent] keeps the current list visible (pull to
  /// refresh, refresh after an action on the detail screen).
  Future<void> fetchOrders({bool silent = false}) async {
    if (!silent) isLoading.value = true;
    errorMessage.value = null;
    try {
      final result = await OrderService.getOrders();
      orders.assignAll(result);
    } catch (e) {
      final error = AppException.from(e);
      if (!silent || orders.isEmpty) errorMessage.value = error.message;
    } finally {
      isLoading.value = false;
    }
  }

  void onChangeTab(int index) => selectedTab.value = index;

  void openDetail(OrderSummary order) {
    AppNavigatorUtils.goToScreen(
      Get.context!,
      AppRoutes.orderDetail,
      parameters: {'orderId': order.id},
    );
  }
}
