/// Address type of `AddressRequest.type` / `AddressResponse.type`.
enum AddressType {
  home('HOME'),
  office('OFFICE'),
  other('OTHER');

  const AddressType(this.code);

  final String code;

  /// Translation key of the label (`addressBook.type.<CODE>`).
  String get labelKey => 'addressBook.type.$code';

  /// Unknown or missing values fall back to [home] (backend default).
  static AddressType parse(dynamic raw) {
    final value = raw?.toString().trim().toUpperCase() ?? '';
    for (final t in AddressType.values) {
      if (t.code == value) return t;
    }
    return AddressType.home;
  }
}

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
    this.type = AddressType.home,
  });

  final String id;
  final String recipientName;
  final String phone;
  final String line1;
  final String ward;
  final String district;
  final String city;
  final bool isDefault;
  final AddressType type;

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
      type: AddressType.parse(json['type']),
    );
  }

  /// Body of `AddressRequest` (POST/PUT `users/me/addresses`). The backend
  /// requires recipientName, a VN phone, line1 and city.
  Map<String, dynamic> toRequestJson() => {
    'recipientName': recipientName,
    'phone': phone,
    'line1': line1,
    'ward': ward,
    'district': district,
    'city': city,
    'defaultAddress': isDefault,
    'type': type.code,
  };

  /// Street, ward, district and city joined with commas (empty parts skipped).
  String get fullAddress => [
    line1,
    ward,
    district,
    city,
  ].where((e) => e.isNotEmpty).join(', ');
}
