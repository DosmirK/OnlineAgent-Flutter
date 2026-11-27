import '../entities/category.dart';
import '../repositories/sellers_repository.dart';

class GetSellerCategoriesUseCase {
  final SellersRepository _repository;

  GetSellerCategoriesUseCase(this._repository);

  Future<List<Category>> call(int sellerId) {
    return _repository.getSellerCategories(sellerId);
  }
}