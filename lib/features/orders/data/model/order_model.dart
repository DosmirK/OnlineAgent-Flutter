import '../../domain/entities/order.dart';

class OrderModel extends Order {
  const OrderModel({
    required super.id,
    required super.buyerTg,
    required super.sellerId,
    required super.sellerName,
    required super.shopName,
    required super.totalAmount,
    required super.status,
    required super.createdAt,
    super.address,
    super.phone,
    super.gisLink,
    super.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];

    return OrderModel(
      id: _toInt(json['id']),
      buyerTg: _toInt(json['buyer_tg']),
      sellerId: _toInt(json['seller_id']),
      sellerName: json['seller_name']?.toString() ?? 'Поставщик',
      shopName: json['shop_name']?.toString() ?? '',
      totalAmount: _toDouble(json['total_amount']),
      status: json['status']?.toString() ?? 'unknown',
      createdAt: DateTime.tryParse(
        json['created_at']?.toString() ?? '',
      ),
      address: json['address']?.toString(),
      phone: json['phone']?.toString(),
      gisLink: json['gis_link']?.toString(),
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => OrderItem(
                  productId: _toInt(item['product_id']),
                  productName:
                      item['product_name']?.toString() ?? 'Товар',
                  price: _toDouble(item['price']),
                  quantity: _toInt(item['quantity']),
                  totalPrice: _toDouble(item['total_price']),
                  amount: item['amount']?.toString(),
                ),
              )
              .toList()
          : const [],
    );
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}