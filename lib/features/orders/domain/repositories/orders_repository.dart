import '../entities/create_order_item.dart';
import '../entities/order.dart';

abstract class OrdersRepository {
  Future<Map<String, dynamic>> createOrder({
    required int buyerTg,
    required int sellerId,
    required List<CreateOrderItem> items,
  });

  Future<List<Order>> getBuyerOrders({
    required int buyerTg,
    int limit = 20,
    int offset = 0,
  });

  Future<Order> getOrderDetails({
    required int buyerTg,
    required int orderId,
  });
}