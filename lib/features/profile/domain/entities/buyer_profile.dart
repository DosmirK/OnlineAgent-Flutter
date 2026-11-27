class BuyerProfile {
  final int tgId;
  final String shopName;
  final String phone;
  final String? gisLink;
  final int? cityId;
  final String? cityName;
  final int? districtId;
  final String? districtName;

  const BuyerProfile({
    required this.tgId,
    required this.shopName,
    required this.phone,
    this.gisLink,
    this.cityId,
    this.cityName,
    this.districtId,
    this.districtName,
  });
}