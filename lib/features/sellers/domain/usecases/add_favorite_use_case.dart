import '../repositories/sellers_repository.dart';

class AddFavoriteUseCase {
  final SellersRepository _repository;

  AddFavoriteUseCase(this._repository);

  Future<void> call(int sellerId) {
    return _repository.addFavorite(sellerId);
  }
}