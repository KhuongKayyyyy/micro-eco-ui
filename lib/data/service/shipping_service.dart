import 'package:ecommerce_app/constants/api_path.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:ecommerce_app/data/dio/dio_service.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/model/checkout/shipping_models.dart';
import 'package:get/get.dart';

/// Shipping API (`api/v1/shipping`). Failures surface as [AppException].
class ShippingService {
  ShippingService._();

  static DioService get _dio => Get.find<DioService>();

  static Future<List<ShippingProviderModel>> getProviders() async {
    final data = await _dio.get<dynamic>(
      path: ApiPath.shippingProviders,
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! List) {
      throw AppException.from(StateError('Invalid providers'));
    }
    return data
        .whereType<Map>()
        .map((e) => ShippingProviderModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// [weight] is in kg. The backend only adds a lower location fee when
  /// [province] is exactly `Hanoi` or `HCMC`.
  static Future<ShippingFeeEstimate> estimateFee({
    num? weight,
    String? province,
    String? district,
  }) async {
    final data = await _dio.get<dynamic>(
      path: ApiPath.shippingFeeEstimate,
      parameters: {
        if (weight != null) 'weight': weight,
        if (province != null && province.isNotEmpty) 'province': province,
        if (district != null && district.isNotEmpty) 'district': district,
      },
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! Map) throw AppException.from(StateError('Invalid fee'));
    return ShippingFeeEstimate.fromJson(Map<String, dynamic>.from(data));
  }
}
