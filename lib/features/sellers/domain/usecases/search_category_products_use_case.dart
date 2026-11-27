import '../entities/product_page.dart';
import '../repositories/sellers_repository.dart';

class SearchCategoryProductsUseCase {
  final SellersRepository _repository;

  SearchCategoryProductsUseCase(this._repository);

  Future<ProductPage> call({
    required int sellerId,
    required int categoryId,
    required String search,
    int page = 1,
    int limit = 20,
  }) {
    return _repository.searchCategoryProducts(
      sellerId: sellerId,
      categoryId: categoryId,
      search: search,
      page: page,
      limit: limit,
    );
  }
}