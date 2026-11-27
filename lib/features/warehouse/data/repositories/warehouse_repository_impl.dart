import 'package:dio/dio.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/warehouse_product.dart';
import '../../domain/repositories/warehouse_repository.dart';
import '../datasources/warehouse_remote_data_source.dart';
import '../models/warehouse_product_model.dart';

class WarehouseRepositoryImpl implements WarehouseRepository {
  final WarehouseRemoteDataSource _dataSource;

  WarehouseRepositoryImpl(this._dataSource);

  @override
  Future<List<WarehouseProduct>> getWarehouse({
    required int buyerTg,
  }) async {
    try {
      final jsonList = await _dataSource.getWarehouse(
        buyerTg: buyerTg,
      );

      return jsonList
          .map((json) => WarehouseProductModel.fromJson(json).toEntity())
          .toList();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException(
        message: 'Сервер вернул данные склада в неверном формате.',
      );
    } on TypeError {
      throw const ApiException(
        message: 'Не удалось обработать данные склада.',
      );
    }
  }

  @override
  Future<WarehouseProduct> updateWarehouseProduct({
    required int buyerTg,
    required int productId,
    required int minimumStock,
    required int currentStock,
  }) async {
    try {
      final response = await _dataSource.updateWarehouseProduct(
        buyerTg: buyerTg,
        productId: productId,
        minimumStock: minimumStock,
        currentStock: currentStock,
      );

      if (response['success'] != true) {
        throw ApiException(
          message: response['error'] as String? ??
              'Не удалось обновить товар.',
        );
      }

      final products = await _dataSource.getWarehouse(
        buyerTg: buyerTg,
      );

      final updatedJson = products.firstWhere(
        (item) => (item['product_id'] as num).toInt() == productId,
      );

      return WarehouseProductModel.fromJson(updatedJson).toEntity();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException(
        message: 'Сервер вернул данные в неверном формате.',
      );
    } on TypeError {
      throw const ApiException(
        message: 'Не удалось обработать ответ сервера.',
      );
    } on StateError {
      throw const ApiException(
        message: 'Обновлённый товар не найден на складе.',
      );
    }
  }

  @override
  Future<void> deleteWarehouseProduct({
    required int buyerTg,
    required int productId,
  }) async {
    try {
      final response = await _dataSource.deleteWarehouseProduct(
        buyerTg: buyerTg,
        productId: productId,
      );

      if (response['success'] != true) {
        throw ApiException(
          message: response['error'] as String? ??
              'Не удалось удалить товар.',
        );
      }
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on ApiException {
      rethrow;
    } on TypeError {
      throw const ApiException(
        message: 'Не удалось обработать ответ сервера.',
      );
    }
  }
}