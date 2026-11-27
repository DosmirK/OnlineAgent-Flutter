import '../entities/create_order_item.dart';
import '../repositories/orders_repository.dart';

class CreateOrderUseCase {
  final OrdersRepository _repository;

  CreateOrderUseCase(this._repository);

  Future<Map<String, dynamic>> call({
    required int buyerTg,
    required int sellerId,
    required List<CreateOrderItem> items,
  }) {
    if (items.isEmpty) {
      throw ArgumentError('Нельзя создать пустой заказ');
    }

    if (items.any((item) =>
        item.productId <= 0 || item.quantity <= 0)) {
      throw ArgumentError('Некорректные товары в заказе');
    }

    return _repository.createOrder(
      buyerTg: buyerTg,
      sellerId: sellerId,
      items: items,
    );
  }
}