import '../../../../core/network/api_client.dart';

class OrdersRemoteDataSource {
  final ApiClient _apiClient;

  OrdersRemoteDataSource(this._apiClient);

  Future<Map<String, dynamic>> createOrder({
    required int buyerTg,
    required int sellerId,
    required List<Map<String, dynamic>> items,
  }) async {
    final response = await _apiClient.dio.post(
      '/orders/',
      data: {
        'buyer_tg': buyerTg,
        'seller_id': sellerId,
        'items': items,
      },
    );

    if (response.data is! Map) {
      throw const FormatException(
        'Некорректный формат ответа сервера',
      );
    }

    return Map<String, dynamic>.from(response.data);
  }

  Future<List<dynamic>> getBuyerOrders({
    required int buyerTg,
    int limit = 20,
    int offset = 0,
  }) async {
    final response = await _apiClient.dio.get(
      '/orders/',
      queryParameters: {
        'buyer_tg': buyerTg,
        'limit': limit,
        'offset': offset,
      },
    );

    final data = response.data;

    if (data is List) return data;

    if (data is Map && data['orders'] is List) {
      return data['orders'] as List;
    }

    throw const FormatException(
      'Некорректный формат истории заказов',
    );
  }

  Future<Map<String, dynamic>> getOrderDetails({
    required int buyerTg,
    required int orderId,
  }) async {
    final response = await _apiClient.dio.get(
      '/orders/$orderId',
      queryParameters: {
        'buyer_tg': buyerTg,
      },
    );

    final data = response.data;

    if (data is Map && data['order'] is Map) {
      return Map<String, dynamic>.from(data['order']);
    }

    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    throw const FormatException(
      'Некорректный формат деталей заказа',
    );
  }
}