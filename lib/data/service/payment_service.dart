import 'package:dio/dio.dart';
import 'package:ecommerce_app/constants/api_path.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:ecommerce_app/data/dio/dio_service.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/model/checkout/checkout_result_model.dart';
import 'package:get/get.dart';

/// Payment API (`api/v1/payments`). The backend accepts any non-blank
/// `provider`; the simulated online method uses [demoProvider].
class PaymentService {
  PaymentService._();

  static const String demoProvider = 'DEMO';
  static const String currencyVnd = 'VND';

  static DioService get _dio => Get.find<DioService>();

  static PaymentIntentModel _parse(dynamic data) {
    if (data is! Map) throw AppException.from(StateError('Invalid payment'));
    return PaymentIntentModel.fromJson(Map<String, dynamic>.from(data));
  }

  /// Creates a payment intent. Reuse the same [idempotencyKey] when retrying
  /// one attempt so the backend returns the original intent.
  static Future<PaymentIntentModel> createIntent({
    required String orderId,
    required num amount,
    required String idempotencyKey,
    String currency = currencyVnd,
    String provider = demoProvider,
  }) async {
    final data = await _dio.post<dynamic>(
      path: ApiPath.paymentIntents,
      data: {
        'orderId': orderId,
        'amount': amount,
        'currency': currency,
        'provider': provider,
      },
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
      baseUrl: AppEnv.apiBaseUrl,
    );
    return _parse(data);
  }

  /// Confirms an intent; returns the created payment (status AUTHORIZED).
  static Future<PaymentIntentModel> confirmIntent(String intentId) async {
    final data = await _dio.post<dynamic>(
      path: ApiPath.fill(ApiPath.paymentIntentConfirm, {'id': intentId}),
      baseUrl: AppEnv.apiBaseUrl,
    );
    return _parse(data);
  }
}
