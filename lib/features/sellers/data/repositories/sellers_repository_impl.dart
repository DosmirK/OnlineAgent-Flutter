import 'package:dio/dio.dart';
import '../../domain/entities/ready_order_item.dart';
import '../models/ready_order_item_model.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product_page.dart';
import '../../domain/entities/seller.dart';
import '../../domain/repositories/sellers_repository.dart';
import '../datasources/sellers_remote_data_source.dart';
import '../models/category_model.dart';
import '../models/product_page_model.dart';
import '../models/seller_model.dart';

class SellersRepositoryImpl implements SellersRepository {
  final SellersRemoteDataSource _dataSource;

  SellersRepositoryImpl(this._dataSource);

  @override
  Future<List<Seller>> getSellers() async {
    try {
      final jsonList = await _dataSource.getSellers();

      return jsonList.map((json) {
        return SellerModel.fromJson(json).toEntity();
      }).toList();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException(
        message: 'Сервер вернул данные в неверном формате.',
      );
    } on TypeError {
      throw const ApiException(message: 'Не удалось обработать ответ сервера.');
    }
  }

  @override
  Future<List<Category>> getSellerCategories(int sellerId) async {
    try {
      final jsonList = await _dataSource.getSellerCategories(sellerId);

      return jsonList.map((json) {
        return CategoryModel.fromJson(json).toEntity();
      }).toList();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException(
        message: 'Сервер вернул данные в неверном формате.',
      );
    } on TypeError {
      throw const ApiException(message: 'Не удалось обработать ответ сервера.');
    }
  }

  @override
  Future<ProductPage> getCategoryProducts({
    required int sellerId,
    required int categoryId,
    required int page,
    required int limit,
  }) async {
    try {
      final json = await _dataSource.getCategoryProducts(
        sellerId: sellerId,
        categoryId: categoryId,
        page: page,
        limit: limit,
      );

      return ProductPageModel.fromJson(json).toEntity();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException(
        message: 'Сервер вернул данные в неверном формате.',
      );
    } on TypeError {
      throw const ApiException(message: 'Не удалось обработать ответ сервера.');
    }
  }

  @override
  Future<ProductPage> searchSellerProducts({
    required int sellerId,
    required String search,
    required int page,
    required int limit,
  }) async {
    try {
      final json = await _dataSource.searchSellerProducts(
        sellerId: sellerId,
        search: search,
        page: page,
        limit: limit,
      );

      return ProductPageModel.fromJson(json).toEntity();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException(
        message: 'Сервер вернул данные в неверном формате.',
      );
    } on TypeError {
      throw const ApiException(message: 'Не удалось обработать ответ сервера.');
    }
  }

  @override
  Future<List<ReadyOrderItem>> getReadyOrder({
    required int sellerId,
    required int buyerTg,
  }) async {
    try {
      final jsonList = await _dataSource.getReadyOrder(
        sellerId: sellerId,
        buyerTg: buyerTg,
      );

      return jsonList.map((json) {
        return ReadyOrderItemModel.fromJson(json).toEntity();
      }).toList();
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
    }
  }

    @override
  Future<ProductPage> searchCategoryProducts({
    required int sellerId,
    required int categoryId,
    required String search,
    required int page,
    required int limit,
  }) async {
    try {
      final json = await _dataSource.searchCategoryProducts(
        sellerId: sellerId,
        categoryId: categoryId,
        search: search,
        page: page,
        limit: limit,
      );

      return ProductPageModel.fromJson(json).toEntity();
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
    }
  }


  @override
  Future<List<Seller>> getFavoriteSellers() async {
    try {
      final jsonList = await _dataSource.getFavoriteSellers();

      return jsonList.map((json) {
        return SellerModel.fromJson(json).toEntity();
      }).toList();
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
    }
  }

  @override
  Future<void> addFavorite(int sellerId) async {
    try {
      await _dataSource.addFavorite(sellerId);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on ApiException {
      rethrow;
    }
  }

  @override
  Future<void> removeFavorite(int sellerId) async {
    try {
      await _dataSource.removeFavorite(sellerId);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    } on ApiException {
      rethrow;
    }
  }

}