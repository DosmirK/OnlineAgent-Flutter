import '../../domain/entities/product.dart';

class ProductModel {
  final int id;
  final int sellerId;
  final int? categoryId;
  final String name;
  final String? amount;
  final double price;
  final int stock;
  final String? image;
  final String? barcode;
  final String? categoryName;

  const ProductModel({
    required this.id,
    required this.sellerId,
    required this.categoryId,
    required this.name,
    required this.amount,
    required this.price,
    required this.stock,
    required this.image,
    required this.barcode,
    required this.categoryName,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: (json['id'] as num).toInt(),
      sellerId: (json['seller_id'] as num).toInt(),
      categoryId: (json['category_id'] as num?)?.toInt(),
      name: json['name'] as String,
      amount: json['amount']?.toString(),
      price: double.parse(json['price'].toString()),
      stock: (json['stock'] as num).toInt(),
      image: json['image']?.toString(),
      barcode: json['barcode']?.toString(),
      categoryName: json['category_name']?.toString(),
    );
  }

  Product toEntity() {
    return Product(
      id: id,
      sellerId: sellerId,
      categoryId: categoryId,
      name: name,
      amount: amount,
      price: price,
      stock: stock,
      image: image,
      barcode: barcode,
      categoryName: categoryName,
    );
  }
}