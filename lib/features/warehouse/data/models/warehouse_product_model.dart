import '../../domain/entities/warehouse_product.dart';

class WarehouseProductModel {
  final int id;
  final int buyerTg;
  final int productId;

  final String name;
  final String? amount;
  final double price;
  final String? image;
  final String? barcode;

  final int minimumStock;
  final int currentStock;

  const WarehouseProductModel({
    required this.id,
    required this.buyerTg,
    required this.productId,
    required this.name,
    this.amount,
    required this.price,
    this.image,
    this.barcode,
    required this.minimumStock,
    required this.currentStock,
  });

  factory WarehouseProductModel.fromJson(Map<String, dynamic> json) {
    return WarehouseProductModel(
      id: (json['id'] as num).toInt(),
      buyerTg: (json['buyer_tg'] as num).toInt(),
      productId: (json['product_id'] as num).toInt(),
      name: json['name'] as String,
      amount: json['amount'] as String?,
      price: (json['price'] as num).toDouble(),
      image: json['image'] as String?,
      barcode: json['barcode'] as String?,
      minimumStock: (json['minimum_stock'] as num).toInt(),
      currentStock: (json['current_stock'] as num).toInt(),
    );
  }

  WarehouseProduct toEntity() {
    return WarehouseProduct(
      id: id,
      buyerTg: buyerTg,
      productId: productId,
      name: name,
      amount: amount,
      price: price,
      image: image,
      barcode: barcode,
      minimumStock: minimumStock,
      currentStock: currentStock,
    );
  }
}