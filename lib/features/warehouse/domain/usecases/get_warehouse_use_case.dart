import '../entities/warehouse_product.dart';
import '../repositories/warehouse_repository.dart';

class GetWarehouseUseCase {
  final WarehouseRepository _repository;

  GetWarehouseUseCase(this._repository);

  Future<List<WarehouseProduct>> call({
    required int buyerTg,
  }) {
    return _repository.getWarehouse(buyerTg: buyerTg);
  }
}