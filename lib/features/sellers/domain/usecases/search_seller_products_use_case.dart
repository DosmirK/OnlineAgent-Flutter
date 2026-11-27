import '../entities/product_page.dart';
import '../repositories/sellers_repository.dart';

class SearchSellerProductsUseCase {
  final SellersRepository _repository;

  SearchSellerProductsUseCase(this._repository);

  Future<ProductPage> call({
    required int sellerId,
    required String search,
    int page = 1,
    int limit = 20,
  }) {
    return _repository.searchSellerProducts(
      sellerId: sellerId,
      search: search,
      page: page,
      limit: limit,
    );
  }
}