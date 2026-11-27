import '../entities/ready_order_item.dart';
import '../repositories/sellers_repository.dart';

class GetReadyOrderUseCase {
  final SellersRepository _repository;

  GetReadyOrderUseCase(this._repository);

  Future<List<ReadyOrderItem>> call({
    required int sellerId,
    required int buyerTg,
  }) {
    return _repository.getReadyOrder(
      sellerId: sellerId,
      buyerTg: buyerTg,
    );
  }
}