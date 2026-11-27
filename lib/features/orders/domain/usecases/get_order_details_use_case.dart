import '../entities/order.dart';
import '../repositories/orders_repository.dart';

class GetOrderDetailsUseCase {
  final OrdersRepository _repository;

  GetOrderDetailsUseCase(this._repository);

  Future<Order> call({
    required int buyerTg,
    required int orderId,
  }) {
    return _repository.getOrderDetails(
      buyerTg: buyerTg,
      orderId: orderId,
    );
  }
}