import 'package:ecommerce_app/constants/api_path.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:ecommerce_app/data/dio/dio_service.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/model/address_model.dart';
import 'package:ecommerce_app/model/address/user_address_model.dart';
import 'package:get/get.dart';

class AddressService {
  final DioService dioService = Get.find<DioService>();

  /// Mock list still used by the Address Book screen (not migrated yet).
  static Future<List<AddressModel>> getAddresses() async {
    // Simulate fetching delay
    await Future.delayed(const Duration(milliseconds: 1500));
    return mockAddresses;
  }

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

  /// `POST users/me/addresses`. Returns the saved address with its id.
  static Future<UserAddressModel> addMyAddress(UserAddressModel address) async {
    final data = await Get.find<DioService>().post<dynamic>(
      path: ApiPath.userMeAddresses,
      data: address.toRequestJson(),
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! Map) throw AppException.from(StateError('Invalid address'));
    return UserAddressModel.fromJson(Map<String, dynamic>.from(data));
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
