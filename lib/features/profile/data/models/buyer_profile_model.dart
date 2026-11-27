import '../../domain/entities/buyer_profile.dart';

class BuyerProfileModel {
  final int tgId;
  final String shopName;
  final String phone;
  final String? gisLink;
  final int? cityId;
  final String? cityName;
  final int? districtId;
  final String? districtName;

  const BuyerProfileModel({
    required this.tgId,
    required this.shopName,
    required this.phone,
    this.gisLink,
    this.cityId,
    this.cityName,
    this.districtId,
    this.districtName,
  });

  factory BuyerProfileModel.fromJson(Map<String, dynamic> json) {
    return BuyerProfileModel(
      tgId: (json['tg_id'] as num).toInt(),
      shopName: json['shop_name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      gisLink: json['gis_link'] as String?,
      cityId: (json['city_id'] as num?)?.toInt(),
      cityName: json['city_name'] as String?,
      districtId: (json['district_id'] as num?)?.toInt(),
      districtName: json['district_name'] as String?,
    );
  }

  BuyerProfile toEntity() {
    return BuyerProfile(
      tgId: tgId,
      shopName: shopName,
      phone: phone,
      gisLink: gisLink,
      cityId: cityId,
      cityName: cityName,
      districtId: districtId,
      districtName: districtName,
    );
  }
}