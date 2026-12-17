import 'package:dio/dio.dart';
import 'package:ecommerce_app/constants/api_path.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:ecommerce_app/data/dio/dio_service.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/model/checkout/checkout_result_model.dart';
import 'package:ecommerce_app/model/order/order.dart';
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

  /// `GET orders`: every order of the signed-in user. The summary has no
  /// date; the backend returns insertion order, so the list is reversed to
  /// show the newest order first.
  static Future<List<OrderSummary>> getOrders() async {
    final data = await _dio.get<dynamic>(
      path: ApiPath.orders,
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! List) throw AppException.from(StateError('Invalid orders'));
    return data
        .whereType<Map>()
        .map((e) => OrderSummary.fromJson(Map<String, dynamic>.from(e)))
        .toList()
        .reversed
        .toList();
  }

  /// `GET orders/{orderId}`.
  static Future<OrderDetail> getOrderDetail(String orderId) async {
    final data = await _dio.get<dynamic>(
      path: ApiPath.fill(ApiPath.orderById, {'orderId': orderId}),
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! Map) throw AppException.from(StateError('Invalid order'));
    return OrderDetail.fromJson(Map<String, dynamic>.from(data));
  }

  /// `GET orders/{orderId}/timeline`.
  static Future<List<OrderTimelineEvent>> getTimeline(String orderId) async {
    final data = await _dio.get<dynamic>(
      path: ApiPath.fill(ApiPath.orderTimeline, {'orderId': orderId}),
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! Map) throw AppException.from(StateError('Invalid timeline'));
    return OrderTimelineEvent.listFrom(data['events']);
  }

  /// `POST orders/{orderId}/cancel` (204). The backend accepts any state.
  static Future<void> cancel(String orderId) async {
    await _dio.post<dynamic>(
      path: ApiPath.fill(ApiPath.orderCancel, {'orderId': orderId}),
      baseUrl: AppEnv.apiBaseUrl,
    );
  }

  /// `POST orders/{orderId}/confirm-received` (204). Sets DELIVERED.
  static Future<void> confirmReceived(String orderId) async {
    await _dio.post<dynamic>(
      path: ApiPath.fill(ApiPath.orderConfirmReceived, {'orderId': orderId}),
      baseUrl: AppEnv.apiBaseUrl,
    );
  }
}
