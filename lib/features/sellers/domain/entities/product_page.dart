import 'product.dart';

class ProductPage {
  final List<Product> products;
  final int page;
  final int limit;
  final bool hasNext;

  const ProductPage({
    required this.products,
    required this.page,
    required this.limit,
    required this.hasNext,
  });
}