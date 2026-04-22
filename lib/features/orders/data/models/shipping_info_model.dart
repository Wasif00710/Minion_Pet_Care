class ShippingInfoModel {
  const ShippingInfoModel({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.addressLine,
    required this.city,
    required this.area,
    required this.postalCode,
    required this.instructions,
  });

  const ShippingInfoModel.empty()
      : fullName = '',
        email = '',
        phone = '',
        addressLine = '',
        city = '',
        area = '',
        postalCode = '',
        instructions = '';

  final String fullName;
  final String email;
  final String phone;
  final String addressLine;
  final String city;
  final String area;
  final String postalCode;
  final String instructions;

  Map<String, dynamic> toMap() => {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'addressLine': addressLine,
        'city': city,
        'area': area,
        'postalCode': postalCode,
        'instructions': instructions,
      };
}
