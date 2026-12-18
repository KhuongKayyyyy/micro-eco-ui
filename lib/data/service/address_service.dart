import 'package:ecommerce_app/constants/api_path.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:ecommerce_app/data/dio/dio_service.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/model/address_model.dart';
import 'package:ecommerce_app/model/address/user_address_model.dart';
import 'package:get/get.dart';

class AddressService {
  final DioService dioService = Get.find<DioService>();

  /// `GET users/me/addresses` (signed-in user). Default address first.
  static Future<List<UserAddressModel>> getMyAddresses() async {
    final data = await Get.find<DioService>().get<dynamic>(
      path: ApiPath.userMeAddresses,
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! List) {
      throw AppException.from(StateError('Invalid addresses'));
    }
    final list = data
        .whereType<Map>()
        .map((e) => UserAddressModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    list.sort((a, b) {
      if (a.isDefault == b.isDefault) return 0;
      return a.isDefault ? -1 : 1;
    });
    return list;
  }

  /// `POST users/me/addresses`. Returns the saved address with its id. The
  /// backend makes the first address default and clears the flag on the
  /// others when `defaultAddress` is true.
  static Future<UserAddressModel> addMyAddress(UserAddressModel address) async {
    final data = await Get.find<DioService>().post<dynamic>(
      path: ApiPath.userMeAddresses,
      data: address.toRequestJson(),
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! Map) throw AppException.from(StateError('Invalid address'));
    return UserAddressModel.fromJson(Map<String, dynamic>.from(data));
  }

  /// `PUT users/me/addresses/{addressId}`. Sending `defaultAddress: false`
  /// does not clear the flag on the backend; only `true` changes it.
  static Future<UserAddressModel> updateMyAddress(
    UserAddressModel address,
  ) async {
    final data = await Get.find<DioService>().put<dynamic>(
      path: ApiPath.fill(ApiPath.userMeAddressById, {
        'addressId': address.id,
      }),
      data: address.toRequestJson(),
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! Map) throw AppException.from(StateError('Invalid address'));
    return UserAddressModel.fromJson(Map<String, dynamic>.from(data));
  }

  /// `DELETE users/me/addresses/{addressId}` (204). When the default address
  /// is deleted the backend makes the first remaining address default, so
  /// callers reload the list.
  static Future<void> deleteMyAddress(String addressId) async {
    await Get.find<DioService>().delete<dynamic>(
      path: ApiPath.fill(ApiPath.userMeAddressById, {'addressId': addressId}),
      baseUrl: AppEnv.apiBaseUrl,
    );
  }

  /// `POST cart/select-shipping-address`. The cart only stores the id.
  static Future<void> selectCartShippingAddress(String addressId) async {
    await Get.find<DioService>().post<dynamic>(
      path: ApiPath.cartSelectShippingAddress,
      data: {'addressId': addressId},
      baseUrl: AppEnv.apiBaseUrl,
    );
  }

  Future<List<ProvinceModel>> getAllProvinces() async {
    final response = await dioService.get<List<dynamic>>(
      baseUrl: BaseURL.address,
      path: ApiPath.getAllProvinces,
    );
    return response
        .map(
          (e) => ProvinceModel.fromJson(
            Map<String, dynamic>.from(e as Map<dynamic, dynamic>),
          ),
        )
        .toList();
  }

  Future<List<WardModel>> getWards(int provinceCode) async {
    final response = await dioService.get<Map<String, dynamic>>(
      baseUrl: BaseURL.address,
      path: ApiPath.provinceByCode(provinceCode),
      parameters: const {'depth': '2'},
    );
    final wardsJson = response['wards'];
    if (wardsJson is! List<dynamic>) return [];
    return wardsJson
        .map(
          (e) => WardModel.fromJson(
            Map<String, dynamic>.from(e as Map<dynamic, dynamic>),
          ),
        )
        .toList();
  }
}
