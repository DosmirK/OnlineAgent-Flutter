import 'package:flutter/material.dart';
import '../../domain/entities/order.dart';
import '../../domain/usecases/get_buyer_orders_use_case.dart';

class OrdersViewModel extends ChangeNotifier {
  final GetBuyerOrdersUseCase _getBuyerOrdersUseCase;
  final int buyerTg;

  OrdersViewModel({
    required GetBuyerOrdersUseCase getBuyerOrdersUseCase,
    required this.buyerTg,
  }) : _getBuyerOrdersUseCase = getBuyerOrdersUseCase {
    loadOrders();
  }

  List<Order> orders = [];
  bool isLoading = false;
  String? error;

  Future<void> loadOrders() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      orders = await _getBuyerOrdersUseCase(
        buyerTg: buyerTg,
        limit: 20,
        offset: 0,
      );
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}