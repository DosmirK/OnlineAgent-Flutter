
class Seller {
  final int id;
  final String shopName;
  final bool isFavorite;
  final String? deliveryDay;

  const Seller({
    required this.id,
    required this.shopName,
    this.isFavorite = false,
    this.deliveryDay,
  });
}