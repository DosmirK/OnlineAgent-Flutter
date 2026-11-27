import 'package:flutter/foundation.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/warehouse_product.dart';
import '../../domain/usecases/get_warehouse_use_case.dart';
import '../../domain/usecases/update_warehouse_product_use_case.dart';
import '../../domain/usecases/delete_warehouse_product_use_case.dart';

class WarehouseViewModel extends ChangeNotifier {
  final GetWarehouseUseCase _getWarehouseUseCase;
  final UpdateWarehouseProductUseCase _updateWarehouseProductUseCase;
  final DeleteWarehouseProductUseCase _deleteWarehouseProductUseCase;

  final int buyerTg;

  WarehouseViewModel({
    required GetWarehouseUseCase getWarehouseUseCase,
    required UpdateWarehouseProductUseCase updateWarehouseProductUseCase,
    required DeleteWarehouseProductUseCase deleteWarehouseProductUseCase,
    required this.buyerTg,
  })  : _getWarehouseUseCase = getWarehouseUseCase,
        _updateWarehouseProductUseCase = updateWarehouseProductUseCase,
        _deleteWarehouseProductUseCase = deleteWarehouseProductUseCase;

  List<WarehouseProduct> _products = [];
  List<WarehouseProduct> get products => List.unmodifiable(_products);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  final Set<int> _updatingProductIds = {};
  bool isUpdating(int productId) =>
      _updatingProductIds.contains(productId);

  final Set<int> _deletingProductIds = {};
  bool isDeleting(int productId) =>
      _deletingProductIds.contains(productId);

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _actionError;
  String? get actionError => _actionError;

  bool _isDisposed = false;

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  Future<void> loadWarehouse() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      _products = await _getWarehouseUseCase(
        buyerTg: buyerTg,
      );
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Не удалось загрузить склад.';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> updateProduct({
    required int productId,
    required int minimumStock,
    required int currentStock,
  }) async {
    if (_updatingProductIds.contains(productId)) return false;

    _updatingProductIds.add(productId);
    _actionError = null;
    _notify();

    try {
      final updatedProduct = await _updateWarehouseProductUseCase(
        buyerTg: buyerTg,
        productId: productId,
        minimumStock: minimumStock,
        currentStock: currentStock,
      );

      _products = _products.map((product) {
        return product.productId == productId
            ? updatedProduct
            : product;
      }).toList();

      return true;
    } on ApiException catch (error) {
      _actionError = error.message;
      return false;
    } catch (_) {
      _actionError = 'Не удалось обновить товар.';
      return false;
    } finally {
      _updatingProductIds.remove(productId);
      _notify();
    }
  }

  Future<bool> deleteProduct(int productId) async {
    if (_deletingProductIds.contains(productId)) return false;

    _deletingProductIds.add(productId);
    _actionError = null;
    _notify();

    try {
      await _deleteWarehouseProductUseCase(
        buyerTg: buyerTg,
        productId: productId,
      );

      _products = _products
          .where((product) => product.productId != productId)
          .toList();

      return true;
    } on ApiException catch (error) {
      _actionError = error.message;
      return false;
    } catch (_) {
      _actionError = 'Не удалось удалить товар.';
      return false;
    } finally {
      _deletingProductIds.remove(productId);
      _notify();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}