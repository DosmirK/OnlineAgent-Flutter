import '../repositories/sellers_repository.dart';

class RemoveFavoriteUseCase {
  final SellersRepository _repository;

  RemoveFavoriteUseCase(this._repository);

  Future<void> call(int sellerId) {
    return _repository.removeFavorite(sellerId);
  }
}