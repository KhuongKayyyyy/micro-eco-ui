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

  /// [weight] is in kg. The fee depends on [providerCode] (GHN by default),
  /// the weight and the destination: urban districts of Hanoi / HCMC are
  /// cheapest and one day faster; diacritics in [province] / [district] are
  /// ignored by the backend. Unknown provider -> 400.
  static Future<ShippingFeeEstimate> estimateFee({
    num? weight,
    String? province,
    String? district,
    String? providerCode,
  }) async {
    final data = await _dio.get<dynamic>(
      path: ApiPath.shippingFeeEstimate,
      parameters: {
        if (weight != null) 'weight': weight,
        if (province != null && province.isNotEmpty) 'province': province,
        if (district != null && district.isNotEmpty) 'district': district,
        if (providerCode != null && providerCode.isNotEmpty)
          'providerCode': providerCode,
      },
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! Map) throw AppException.from(StateError('Invalid fee'));
    return ShippingFeeEstimate.fromJson(Map<String, dynamic>.from(data));
  }

  /// `GET shipping/tracking/{trackingCode}`.
  static Future<ShipmentTracking> track(String trackingCode) async {
    final data = await _dio.get<dynamic>(
      path: ApiPath.fill(ApiPath.shippingTracking, {
        'trackingCode': trackingCode,
      }),
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! Map) throw AppException.from(StateError('Invalid tracking'));
    return ShipmentTracking.fromJson(Map<String, dynamic>.from(data));
  }
}
