
class Product {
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

  const Product({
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
}