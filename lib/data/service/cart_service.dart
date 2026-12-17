import 'package:ecommerce_app/constants/api_path.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:ecommerce_app/data/dio/dio_service.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/model/cart/cart_model.dart';
import 'package:ecommerce_app/model/checkout/checkout_preview_model.dart';
import 'package:get/get.dart';

/// Cart API (`api/v1/cart`). Works with a guest or a user token; the gateway
/// maps the token to the cart owner. Failures surface as [AppException].
class CartService {
  CartService._();

  static DioService get _dio => Get.find<DioService>();

  static String _itemPath(String itemId) => ApiPath.cartItemById.replaceFirst(
    '{itemId}',
    Uri.encodeComponent(itemId),
  );

  static CartModel _parse(dynamic data) {
    if (data is! Map) throw AppException.from(StateError('Invalid cart'));
    return CartModel.fromJson(Map<String, dynamic>.from(data));
  }

  static Future<CartModel> getCart() async {
    final data = await _dio.get<dynamic>(
      path: ApiPath.cart,
      baseUrl: AppEnv.apiBaseUrl,
    );
    return _parse(data);
  }

  static Future<CartModel> addItem({
    required String productId,
    required String sku,
    int quantity = 1,
  }) async {
    final data = await _dio.post<dynamic>(
      path: ApiPath.cartItems,
      data: {'productId': productId, 'sku': sku, 'quantity': quantity},
      baseUrl: AppEnv.apiBaseUrl,
    );
    return _parse(data);
  }

  /// The backend requires `quantity` on every update (`@NotNull @Min(1)`),
  /// so a selection change must send the current quantity as well.
  static Future<CartModel> updateItem(
    String itemId, {
    required int quantity,
    bool? selected,
  }) async {
    final data = await _dio.put<dynamic>(
      path: _itemPath(itemId),
      data: {
        'quantity': quantity,
        if (selected != null) 'selected': selected,
      },
      baseUrl: AppEnv.apiBaseUrl,
    );
    return _parse(data);
  }

  static Future<void> removeItem(String itemId) async {
    await _dio.delete<dynamic>(
      path: _itemPath(itemId),
      baseUrl: AppEnv.apiBaseUrl,
    );
  }

  static Future<void> clear() async {
    await _dio.delete<dynamic>(
      path: ApiPath.cartItems,
      baseUrl: AppEnv.apiBaseUrl,
    );
  }

  static Future<CartModel> applyVoucher(String code) async {
    final data = await _dio.post<dynamic>(
      path: ApiPath.cartApplyVoucher,
      data: {'voucherCode': code},
      baseUrl: AppEnv.apiBaseUrl,
    );
    return _parse(data);
  }

  static Future<void> removeVoucher() async {
    await _dio.delete<dynamic>(
      path: ApiPath.cartVoucher,
      baseUrl: AppEnv.apiBaseUrl,
    );
  }

  /// `GET cart/preview-checkout`: ticked rows with server totals.
  static Future<CheckoutPreviewModel> previewCheckout() async {
    final data = await _dio.get<dynamic>(
      path: ApiPath.cartPreviewCheckout,
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! Map) throw AppException.from(StateError('Invalid preview'));
    return CheckoutPreviewModel.fromJson(Map<String, dynamic>.from(data));
  }
}
