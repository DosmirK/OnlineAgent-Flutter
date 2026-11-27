import '../../../../core/network/api_client.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

class SellersRemoteDataSource {
  final ApiClient _apiClient;

  SellersRemoteDataSource(this._apiClient);

  Future<List<Map<String, dynamic>>> getSellers() async {
    final response = await _apiClient.dio.get('/sellers/');

    final data = Map<String, dynamic>.from(response.data as Map);
    final sellers = data['sellers'] as List;

    return sellers
        .map((seller) => Map<String, dynamic>.from(seller as Map))
        .toList();
  }

  Future<List<Map<String, dynamic>>> getSellerCategories(int sellerId) async {
    final response = await _apiClient.dio.get('/sellers/$sellerId/categories');

    final data = Map<String, dynamic>.from(response.data as Map);
    final categories = data['categories'] as List;

    return categories
        .map((category) => Map<String, dynamic>.from(category as Map))
        .toList();
  }

  Future<Map<String, dynamic>> getCategoryProducts({
    required int sellerId,
    required int categoryId,
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _apiClient.dio.get(
      '/sellers/$sellerId/categories/$categoryId/products',
      queryParameters: {'page': page, 'limit': limit},
    );

    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> searchSellerProducts({
    required int sellerId,
    required String search,
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _apiClient.dio.get(
      '/sellers/$sellerId/products/search',
      queryParameters: {'search': search, 'page': page, 'limit': limit},
    );

    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<List<Map<String, dynamic>>> getReadyOrder({
    required int sellerId,
    required int buyerTg,
  }) async {
    try {
      final response = await _apiClient.dio.get(
        '/warehouse/ready-order/$sellerId',
        queryParameters: {
          'buyer_tg': buyerTg,
        },
      );

      final data = Map<String, dynamic>.from(response.data as Map);
      final items = data['items'] as List;

      return items
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } on DioException catch (error) {
      debugPrint('READY ORDER URL: ${error.requestOptions.uri}');
      debugPrint('READY ORDER STATUS: ${error.response?.statusCode}');
      debugPrint('READY ORDER ERROR: ${error.response?.data}');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> searchCategoryProducts({
    required int sellerId,
    required int categoryId,
    required String search,
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _apiClient.dio.get(
      '/sellers/$sellerId/categories/$categoryId/products/search',
      queryParameters: {
        'search': search,
        'page': page,
        'limit': limit,
      },
    );

    return Map<String, dynamic>.from(response.data as Map);
  }


  Future<List<Map<String, dynamic>>> getFavoriteSellers() async {
    final response = await _apiClient.dio.get('/sellers/favorites');

    final data = Map<String, dynamic>.from(response.data as Map);
    final sellers = data['favorites'] as List;

    return sellers
        .map((seller) => Map<String, dynamic>.from(seller as Map))
        .toList();
  }

  Future<void> addFavorite(int sellerId) async {
    await _apiClient.dio.post('/sellers/$sellerId/favorite');
  }

  Future<void> removeFavorite(int sellerId) async {
    await _apiClient.dio.delete('/sellers/$sellerId/favorite');
  }


}