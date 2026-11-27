import '../../../../core/network/api_client.dart';

class WarehouseRemoteDataSource {
  final ApiClient _apiClient;

  WarehouseRemoteDataSource(this._apiClient);

  Future<List<Map<String, dynamic>>> getWarehouse({
    required int buyerTg,
  }) async {
    final response = await _apiClient.dio.get(
      '/warehouse/',
      queryParameters: {'buyer_tg': buyerTg},
    );

    final data = Map<String, dynamic>.from(response.data as Map);
    final products = data['products'] as List;

    return products
        .map((product) => Map<String, dynamic>.from(product as Map))
        .toList();
  }

  Future<Map<String, dynamic>> updateWarehouseProduct({
    required int buyerTg,
    required int productId,
    required int minimumStock,
    required int currentStock,
  }) async {
    final response = await _apiClient.dio.patch(
      '/warehouse/$productId',
      queryParameters: {
        'buyer_tg': buyerTg,
        'minimum_stock': minimumStock,
        'current_stock': currentStock,
      },
    );

    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> deleteWarehouseProduct({
    required int buyerTg,
    required int productId,
  }) async {
    final response = await _apiClient.dio.delete(
      '/warehouse/$productId',
      queryParameters: {'buyer_tg': buyerTg},
    );

    return Map<String, dynamic>.from(response.data as Map);
  }
}