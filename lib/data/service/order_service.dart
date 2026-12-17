import 'package:dio/dio.dart';
import 'package:ecommerce_app/common/enum/order_status_enum.dart';
import 'package:ecommerce_app/constants/api_path.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:ecommerce_app/data/dio/dio_service.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/model/checkout/checkout_result_model.dart';
import 'package:ecommerce_app/model/order/order.dart';
import 'package:ecommerce_app/model/order/order_item.dart';
import 'package:get/get.dart';

/// Payment method values sent as `CheckoutRequest.paymentMethod`. The backend
/// stores the string as-is (no enum validation).
class PaymentMethodCode {
  PaymentMethodCode._();

  static const String cod = 'COD';
  static const String online = 'ONLINE';
}

/// One line of `CheckoutRequest.items`.
class CheckoutItemRequest {
  const CheckoutItemRequest({
    required this.productId,
    required this.sku,
    required this.quantity,
  });

  final String productId;
  final String sku;
  final int quantity;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'sku': sku,
    'quantity': quantity,
  };
}

class OrderService {
  static DioService get _dio => Get.find<DioService>();

  /// `POST orders/checkout`. Reuse the same [idempotencyKey] for retries of one
  /// attempt; the backend then returns the original order. A 409 means
  /// insufficient stock (`INSUFFICIENT_RESOURCE`, SKUs listed in the message).
  static Future<CheckoutResultModel> checkout({
    required List<CheckoutItemRequest> items,
    required String shippingAddressId,
    required String paymentMethod,
    required String idempotencyKey,
    num? shippingFee,
    num? discount,
  }) async {
    final data = await _dio.post<dynamic>(
      path: ApiPath.orderCheckout,
      data: {
        'items': items.map((e) => e.toJson()).toList(),
        'shippingAddressId': shippingAddressId,
        'paymentMethod': paymentMethod,
        if (shippingFee != null) 'shippingFee': shippingFee,
        if (discount != null) 'discount': discount,
      },
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! Map) throw AppException.from(StateError('Invalid order'));
    return CheckoutResultModel.fromJson(Map<String, dynamic>.from(data));
  }

  // ---------------------------------------------------------------------
  // Mock order list below is replaced in Phase 4.
  // ---------------------------------------------------------------------

  static final List<String> _allStatuses = [
    OrderStatusEnum.pending,
    OrderStatusEnum.processing,
    OrderStatusEnum.shipping,
    OrderStatusEnum.delivered,
    OrderStatusEnum.returned,
    OrderStatusEnum.cancelled,
  ];

  static final List<String> _allShopNames = [
    'Shop 1',
    'Shop 2',
    'Shop 3',
    'Shop 4',
    'Shop 5',
  ];

  /// 101 demo orders with varied statuses and 1-4 items.
  static final List<Order> demoOrders = List.generate(101, (i) {
    final idx = i + 1;

    // Guarantee all statuses appear, then rotate.
    final status = _allStatuses[i % _allStatuses.length];

    final shopName = _allShopNames[i % _allShopNames.length];
    final createdAt = DateTime.now().subtract(Duration(days: i % 120));

    // Varied item count: 1..4
    final itemCount = (i % 4) + 1;

    // Pick different items across orders (deterministic, no randomness).
    final base = (i * 3) % OrderItem.demoItems.length;
    final items = List.generate(itemCount, (j) {
      final item = OrderItem.demoItems[(base + j) % OrderItem.demoItems.length];

      // Vary quantity 1..3
      final qty = ((i + j) % 3) + 1;

      return OrderItem(
        productId: item.productId,
        productName: item.productName,
        productImage: item.productImage,
        productDescription: item.productDescription,
        quantity: qty,
        price: item.price,
      );
    });

    return Order(
      id: 'ORD-${idx.toString().padLeft(4, '0')}',
      createdAt: createdAt,
      items: items,
      status: status,
      shopName: shopName,
    );
  });

  static List<Order> _filterByType(String? type) {
    if (type == null || type.isEmpty || type == 'all') {
      return demoOrders;
    }
    return demoOrders.where((o) => o.status == type).toList();
  }

  static Future<List<Order>> getOrders({
    String? type,
    int page = 1,
    int limit = 101,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final filtered = _filterByType(type);
    final safePage = page < 1 ? 1 : page;
    final safeLimit = limit < 1 ? 0 : limit;
    if (safeLimit == 0) return [];
    return filtered.skip((safePage - 1) * safeLimit).take(safeLimit).toList();
  }
}
