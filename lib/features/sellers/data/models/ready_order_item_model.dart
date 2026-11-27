import '../../domain/entities/ready_order_item.dart';

class ReadyOrderItemModel {
  final int productId;
  final String name;
  final String? image;
  final String? amount;
  final double price;
  final int stock;
  final int minimumStock;
  final int currentStock;
  final int quantityToOrder;

  const ReadyOrderItemModel({
    required this.productId,
    required this.name,
    this.image,
    required this.amount,
    required this.price,
    required this.stock,
    required this.minimumStock,
    required this.currentStock,
    required this.quantityToOrder,
  });

  factory ReadyOrderItemModel.fromJson(Map<String, dynamic> json) {
    return ReadyOrderItemModel(
      productId: (json['product_id'] as num).toInt(),
      name: json['name'] as String,
      image: json['image'] as String?,
      amount: json['amount'] as String?,
      price: (json['price'] as num).toDouble(),
      stock: (json['stock'] as num).toInt(),
      minimumStock: (json['minimum_stock'] as num).toInt(),
      currentStock: (json['current_stock'] as num).toInt(),
      quantityToOrder: (json['quantity_to_order'] as num).toInt(),
    );
  }

  ReadyOrderItem toEntity() {
    return ReadyOrderItem(
      productId: productId,
      name: name,
      image: image,
      amount: amount,
      price: price,
      stock: stock,
      minimumStock: minimumStock,
      currentStock: currentStock,
      quantityToOrder: quantityToOrder,
    );
  }
}