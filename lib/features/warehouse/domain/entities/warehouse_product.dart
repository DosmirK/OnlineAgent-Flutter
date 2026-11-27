class WarehouseProduct {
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

  const WarehouseProduct({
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

  WarehouseProduct copyWith({
    int? minimumStock,
    int? currentStock,
  }) {
    return WarehouseProduct(
      id: id,
      buyerTg: buyerTg,
      productId: productId,
      name: name,
      amount: amount,
      price: price,
      image: image,
      barcode: barcode,
      minimumStock: minimumStock ?? this.minimumStock,
      currentStock: currentStock ?? this.currentStock,
    );
  }
}