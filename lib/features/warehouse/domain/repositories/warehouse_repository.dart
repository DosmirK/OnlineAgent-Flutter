import '../entities/warehouse_product.dart';

abstract class WarehouseRepository {
  Future<List<WarehouseProduct>> getWarehouse({
    required int buyerTg,
  });

  Future<WarehouseProduct> updateWarehouseProduct({
    required int buyerTg,
    required int productId,
    required int minimumStock,
    required int currentStock,
  });

  Future<void> deleteWarehouseProduct({
    required int buyerTg,
    required int productId,
  });
}