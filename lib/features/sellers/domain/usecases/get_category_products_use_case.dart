import '../entities/product_page.dart';
import '../repositories/sellers_repository.dart';

class GetCategoryProductsUseCase {
  final SellersRepository _repository;

  GetCategoryProductsUseCase(this._repository);

  Future<ProductPage> call({
    required int sellerId,
    required int categoryId,
    int page = 1,
    int limit = 20,
  }) {
    return _repository.getCategoryProducts(
      sellerId: sellerId,
      categoryId: categoryId,
      page: page,
      limit: limit,
    );
  }
}