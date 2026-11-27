import '../repositories/warehouse_repository.dart';

class DeleteWarehouseProductUseCase {
  final WarehouseRepository _repository;

  DeleteWarehouseProductUseCase(this._repository);

  Future<void> call({
    required int buyerTg,
    required int productId,
  }) {
    return _repository.deleteWarehouseProduct(
      buyerTg: buyerTg,
      productId: productId,
    );
  }
}