import '../../domain/entities/product_page.dart';
import 'product_model.dart';

class ProductPageModel {
  final List<ProductModel> products;
  final int page;
  final int limit;
  final bool hasNext;

  const ProductPageModel({
    required this.products,
    required this.page,
    required this.limit,
    required this.hasNext,
  });

  factory ProductPageModel.fromJson(Map<String, dynamic> json) {
    final productsJson = json['products'] as List? ?? [];

    return ProductPageModel(
      products: productsJson.map((item) {
        return ProductModel.fromJson(Map<String, dynamic>.from(item as Map));
      }).toList(),
      page: (json['page'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
      hasNext: json['has_next'] as bool,
    );
  }

  ProductPage toEntity() {
    return ProductPage(
      products: products.map((product) => product.toEntity()).toList(),
      page: page,
      limit: limit,
      hasNext: hasNext,
    );
  }
}