import '../entities/seller.dart';
import '../repositories/sellers_repository.dart';

class GetFavoriteSellersUseCase {
  final SellersRepository _repository;

  GetFavoriteSellersUseCase(this._repository);

  Future<List<Seller>> call() {
    return _repository.getFavoriteSellers();
  }
}