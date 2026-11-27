import '../entities/seller.dart';
import '../repositories/sellers_repository.dart';

class GetSellersUseCase {
  final SellersRepository _repository;

  GetSellersUseCase(this._repository);

  Future<List<Seller>> call() {
    return _repository.getSellers();
  }
}