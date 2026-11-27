import 'package:flutter/foundation.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/create_order_item.dart';
import '../../domain/usecases/create_order_use_case.dart';

class CreateOrderViewModel extends ChangeNotifier {
  final CreateOrderUseCase _createOrderUseCase;

  CreateOrderViewModel(this._createOrderUseCase);

  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _response;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get response => _response;

  bool get isSuccess => _response?['success'] == true;

  bool get isPrepaymentRequired =>
      _response?['prepayment']?['is_required'] == true;

  Future<bool> createOrder({
    required int buyerTg,
    required int sellerId,
    required List<CreateOrderItem> items,
  }) async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    _response = null;
    notifyListeners();

    try {
      final result = await _createOrderUseCase(
        buyerTg: buyerTg,
        sellerId: sellerId,
        items: items,
      );

      if (result['success'] != true) {
        _errorMessage =
            result['message']?.toString() ?? 'Не удалось создать заказ';
        return false;
      }

      _response = result;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Ошибка создания заказа: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void reset() {
    _errorMessage = null;
    _response = null;
    notifyListeners();
  }
}