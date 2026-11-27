import '../entities/order.dart';
import '../repositories/orders_repository.dart';

class GetBuyerOrdersUseCase {
  final OrdersRepository _repository;

  GetBuyerOrdersUseCase(this._repository);

  Future<List<Order>> call({
    required int buyerTg,
    int limit = 20,
    int offset = 0,
  }) {
    return _repository.getBuyerOrders(
      buyerTg: buyerTg,
      limit: limit,
      offset: offset,
    );
  }
}