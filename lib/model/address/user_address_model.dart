/// A saved shipping address of the signed-in user
/// (`users/me/addresses` -> `AddressResponse`).
class UserAddressModel {
  const UserAddressModel({
    required this.id,
    required this.recipientName,
    required this.phone,
    required this.line1,
    required this.ward,
    required this.district,
    required this.city,
    required this.isDefault,
  });

  final String id;
  final String recipientName;
  final String phone;
  final String line1;
  final String ward;
  final String district;
  final String city;
  final bool isDefault;

  factory UserAddressModel.fromJson(Map<String, dynamic> json) {
    String text(String key) => json[key]?.toString().trim() ?? '';
    return UserAddressModel(
      id: text('id'),
      recipientName: text('recipientName'),
      phone: text('phone'),
      line1: text('line1'),
      ward: text('ward'),
      district: text('district'),
      city: text('city'),
      isDefault: json['defaultAddress'] == true,
    );
  }

  /// Body of `AddressRequest` (POST/PUT `users/me/addresses`).
  Map<String, dynamic> toRequestJson() => {
    'recipientName': recipientName,
    'phone': phone,
    'line1': line1,
    'ward': ward,
    'district': district,
    'city': city,
    'defaultAddress': isDefault,
  };

  /// Street, ward, district and city joined with commas (empty parts skipped).
  String get fullAddress => [
    line1,
    ward,
    district,
    city,
  ].where((e) => e.isNotEmpty).join(', ');
}
