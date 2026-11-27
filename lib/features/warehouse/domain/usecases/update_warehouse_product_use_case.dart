import '../entities/warehouse_product.dart';
import '../repositories/warehouse_repository.dart';

class UpdateWarehouseProductUseCase {
  final WarehouseRepository _repository;

  UpdateWarehouseProductUseCase(this._repository);

  Future<WarehouseProduct> call({
    required int buyerTg,
    required int productId,
    required int minimumStock,
    required int currentStock,
  }) {
    return _repository.updateWarehouseProduct(
      buyerTg: buyerTg,
      productId: productId,
      minimumStock: minimumStock,
      currentStock: currentStock,
    );
  }
}