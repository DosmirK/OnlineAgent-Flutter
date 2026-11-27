class OrderItem {
  final int productId;
  final String productName;
  final double price;
  final int quantity;
  final double totalPrice;
  final String? amount;

  const OrderItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.totalPrice,
    this.amount,
  });
}

class Order {
  final int id;
  final int buyerTg;
  final int sellerId;
  final String sellerName;
  final String shopName;
  final double totalAmount;
  final String status;
  final DateTime? createdAt;

  final String? address;
  final String? phone;
  final String? gisLink;
  final List<OrderItem> items;

  const Order({
    required this.id,
    required this.buyerTg,
    required this.sellerId,
    required this.sellerName,
    required this.shopName,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    this.address,
    this.phone,
    this.gisLink,
    this.items = const [],
  });
}