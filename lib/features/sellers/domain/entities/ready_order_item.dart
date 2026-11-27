
class ReadyOrderItem {
  final int productId;
  final String name;
  final String? amount;
  final double price;
  final int stock;
  final int minimumStock;
  final int currentStock;
  final int quantityToOrder;
  final String? image;

  const ReadyOrderItem({
    required this.productId,
    required this.name,
    required this.amount,
    required this.price,
    required this.stock,
    required this.minimumStock,
    required this.currentStock,
    required this.quantityToOrder,
    this.image,
  });

  double get totalPrice => price * quantityToOrder;
}