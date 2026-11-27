
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../sellers/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';

enum CartAddResult {
  added,
  differentSeller,
  outOfStock,
}

final cartViewModelProvider = ChangeNotifierProvider<CartViewModel>((ref) {
  return CartViewModel();
});

class CartViewModel extends ChangeNotifier {
  final List<CartItem> _items = [];

  int? _sellerId;
  String? _deliveryDay;

  List<CartItem> get items => List.unmodifiable(_items);

  int? get sellerId => _sellerId;

  String? get deliveryDay => _deliveryDay;

  int get totalItems {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  double get totalPrice {
    return _items.fold(0, (sum, item) => sum + item.totalPrice);
  }

  bool get isEmpty => _items.isEmpty;

  CartAddResult addProduct(
    Product product, {
    String? deliveryDay,
  }) {
    if (product.stock <= 0) {
      return CartAddResult.outOfStock;
    }

    if (_sellerId != null && _sellerId != product.sellerId) {
      return CartAddResult.differentSeller;
    }

    _sellerId ??= product.sellerId;
    _deliveryDay ??= deliveryDay;

    final index = _items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (index != -1) {
      final currentItem = _items[index];

      if (currentItem.quantity >= product.stock) {
        return CartAddResult.outOfStock;
      }

      _items[index] = currentItem.copyWith(
        quantity: currentItem.quantity + 1,
      );
    } else {
      _items.add(
        CartItem(
          product: product,
          quantity: 1,
        ),
      );
    }

    notifyListeners();
    return CartAddResult.added;
  }

  void increaseQuantity(int productId) {
    final index = _items.indexWhere(
      (item) => item.product.id == productId,
    );

    if (index == -1) return;

    final item = _items[index];

    if (item.quantity >= item.product.stock) return;

    _items[index] = item.copyWith(
      quantity: item.quantity + 1,
    );

    notifyListeners();
  }

  void decreaseQuantity(int productId) {
    final index = _items.indexWhere(
      (item) => item.product.id == productId,
    );

    if (index == -1) return;

    final item = _items[index];

    if (item.quantity <= 1) {
      removeProduct(productId);
      return;
    }

    _items[index] = item.copyWith(
      quantity: item.quantity - 1,
    );

    notifyListeners();
  }

  void removeProduct(int productId) {
    _items.removeWhere(
      (item) => item.product.id == productId,
    );

    _updateSellerId();
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _sellerId = null;
    _deliveryDay = null;

    notifyListeners();
  }

  void _updateSellerId() {
    if (_items.isEmpty) {
      _sellerId = null;
      _deliveryDay = null;
    }
  }
}