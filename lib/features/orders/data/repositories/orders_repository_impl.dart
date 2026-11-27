import 'package:dio/dio.dart';
import '../../../../core/network/api_exception.dart';
import '../datasources/orders_remote_data_source.dart';
import '../model/order_model.dart';
import '../../domain/entities/create_order_item.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/orders_repository.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  final OrdersRemoteDataSource _remoteDataSource;

  OrdersRepositoryImpl(this._remoteDataSource);

  @override
  Future<Map<String, dynamic>> createOrder({
    required int buyerTg,
    required int sellerId,
    required List<CreateOrderItem> items,
  }) async {
    try {
      return await _remoteDataSource.createOrder(
        buyerTg: buyerTg,
        sellerId: sellerId,
        items: items.map((item) {
          return {
            'product_id': item.productId,
            'quantity': item.quantity,
          };
        }).toList(),
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    } on ApiException {
      rethrow;
    } on FormatException {
      rethrow;
    } catch (e) {
      throw Exception('Ошибка создания заказа: $e');
    }
  }

  @override
  Future<List<Order>> getBuyerOrders({
    required int buyerTg,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final data = await _remoteDataSource.getBuyerOrders(
        buyerTg: buyerTg,
        limit: limit,
        offset: offset,
      );

      return data
          .whereType<Map>()
          .map(
            (json) => OrderModel.fromJson(
              Map<String, dynamic>.from(json),
            ),
          )
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    } on ApiException {
      rethrow;
    } on FormatException {
      rethrow;
    } catch (e) {
      throw Exception('Ошибка загрузки заказов: $e');
    }
  }

  @override
  Future<Order> getOrderDetails({
    required int buyerTg,
    required int orderId,
  }) async {
    try {
      final data = await _remoteDataSource.getOrderDetails(
        buyerTg: buyerTg,
        orderId: orderId,
      );

      return OrderModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    } on ApiException {
      rethrow;
    } on FormatException {
      rethrow;
    } catch (e) {
      throw Exception('Ошибка загрузки заказа: $e');
    }
  }
}