import '../../domain/entities/seller.dart';

class SellerModel {
  final int id;
  final String shopName;
  final bool isFavorite;
  final String? deliveryDay;

  const SellerModel({
    required this.id,
    required this.shopName,
    this.isFavorite = false,
    this.deliveryDay,
  });

  factory SellerModel.fromJson(Map<String, dynamic> json) {
    return SellerModel(
      id: (json['id'] as num).toInt(),
      shopName: json['shop_name'] as String,
      isFavorite: json['is_favorite'] as bool? ?? false,
      deliveryDay: json['delivery_day'] as String?,
    );
  }

  Seller toEntity() {
    return Seller(
      id: id,
      shopName: shopName,
      isFavorite: isFavorite,
      deliveryDay: deliveryDay,
    );
  }
}