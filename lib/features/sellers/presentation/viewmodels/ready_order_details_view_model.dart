import 'package:flutter/foundation.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/ready_order_item.dart';
import '../../domain/usecases/get_ready_order_use_case.dart';

class ReadyOrderDetailsParams {
  final int sellerId;
  final int buyerTg;

  const ReadyOrderDetailsParams({
    required this.sellerId,
    required this.buyerTg,
  });

  @override
  bool operator ==(Object other) {
    return other is ReadyOrderDetailsParams &&
        other.sellerId == sellerId &&
        other.buyerTg == buyerTg;
  }

  @override
  int get hashCode => Object.hash(sellerId, buyerTg);
}

class ReadyOrderDetailsViewModel extends ChangeNotifier {
  final GetReadyOrderUseCase _getReadyOrderUseCase;
  final int sellerId;
  final int buyerTg;

  ReadyOrderDetailsViewModel({
    required GetReadyOrderUseCase getReadyOrderUseCase,
    required this.sellerId,
    required this.buyerTg,
  }) : _getReadyOrderUseCase = getReadyOrderUseCase;

  List<ReadyOrderItem> _items = [];
  List<ReadyOrderItem> get items => _items;

  final Map<int, int> _quantities = {};
  final Set<int> _removedProductIds = {};

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isDisposed = false;

  List<ReadyOrderItem> get visibleItems {
    return _items
        .where((item) => !_removedProductIds.contains(item.productId))
        .toList();
  }

  bool get isEmpty => visibleItems.isEmpty;

  double get totalPrice {
    return visibleItems.fold(0, (total, item) {
      return total + item.price * quantityFor(item);
    });
  }

  int quantityFor(ReadyOrderItem item) {
    return _quantities[item.productId] ?? item.quantityToOrder;
  }

  void _notifyIfMounted() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<void> loadReadyOrder() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    _notifyIfMounted();

    try {
      final result = await _getReadyOrderUseCase(
        sellerId: sellerId,
        buyerTg: buyerTg,
      );

      _items = result;
      _quantities.clear();
      _removedProductIds.clear();

      for (final item in result) {
        final initialQuantity = item.quantityToOrder;

        _quantities[item.productId] = initialQuantity > item.stock
            ? item.stock
            : initialQuantity;
      }
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Не удалось загрузить готовую заявку.';
    } finally {
      _isLoading = false;
      _notifyIfMounted();
    }
  }

  void increaseQuantity(ReadyOrderItem item) {
    final currentQuantity = quantityFor(item);

    if (currentQuantity >= item.stock) return;

    _quantities[item.productId] = currentQuantity + 1;
    _notifyIfMounted();
  }

  void decreaseQuantity(ReadyOrderItem item) {
    final currentQuantity = quantityFor(item);

    if (currentQuantity <= 1) return;

    _quantities[item.productId] = currentQuantity - 1;
    _notifyIfMounted();
  }

  void removeItem(int productId) {
    _removedProductIds.add(productId);
    _notifyIfMounted();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}