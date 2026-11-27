import '../entities/category.dart';
import '../entities/product_page.dart';
import '../entities/seller.dart';
import '../entities/ready_order_item.dart';

abstract class SellersRepository {
  Future<List<Seller>> getSellers();

  Future<List<Category>> getSellerCategories(int sellerId);

  Future<ProductPage> getCategoryProducts({
    required int sellerId,
    required int categoryId,
    required int page,
    required int limit,
  });

  Future<ProductPage> searchSellerProducts({
    required int sellerId,
    required String search,
    required int page,
    required int limit,
  });

  Future<ProductPage> searchCategoryProducts({
    required int sellerId,
    required int categoryId,
    required String search,
    required int page,
    required int limit,
  });

  Future<List<ReadyOrderItem>> getReadyOrder({
    required int sellerId,
    required int buyerTg,
  });


  Future<List<Seller>> getFavoriteSellers();

  Future<void> addFavorite(int sellerId);

  Future<void> removeFavorite(int sellerId);

}