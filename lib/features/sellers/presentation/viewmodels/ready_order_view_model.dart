import 'package:flutter/foundation.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/seller.dart';
import '../../domain/usecases/get_favorite_sellers_use_case.dart';
import '../../domain/usecases/remove_favorite_use_case.dart';

class ReadyOrderViewModel extends ChangeNotifier {
  final GetFavoriteSellersUseCase _getFavoriteSellersUseCase;
  final RemoveFavoriteUseCase _removeFavoriteUseCase;

  ReadyOrderViewModel({
    required GetFavoriteSellersUseCase getFavoriteSellersUseCase,
    required RemoveFavoriteUseCase removeFavoriteUseCase,
  })  : _getFavoriteSellersUseCase = getFavoriteSellersUseCase,
        _removeFavoriteUseCase = removeFavoriteUseCase;

  List<Seller> _sellers = [];
  List<Seller> get sellers => _sellers;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  final Set<int> _favoriteRequests = {};

  bool isFavoriteProcessing(int sellerId) {
    return _favoriteRequests.contains(sellerId);
  }

  bool _isDisposed = false;

  void _notifyIfMounted() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<void> loadSellers() async {
    if (_isLoading || _isDisposed) return;

    _isLoading = true;
    _errorMessage = null;
    _notifyIfMounted();

    try {
      final result = await _getFavoriteSellersUseCase();

      if (_isDisposed) return;

      _sellers = result;
    } on ApiException catch (error) {
      if (_isDisposed) return;
      _errorMessage = error.message;
    } catch (_) {
      if (_isDisposed) return;
      _errorMessage = 'Не удалось загрузить избранных поставщиков.';
    } finally {
      _isLoading = false;
      _notifyIfMounted();
    }
  }

  Future<void> removeFavorite(int sellerId) async {
    if (_isDisposed || _favoriteRequests.contains(sellerId)) return;

    _favoriteRequests.add(sellerId);
    _errorMessage = null;
    _notifyIfMounted();

    try {
      await _removeFavoriteUseCase(sellerId);

      if (_isDisposed) return;

      _sellers = _sellers
          .where((seller) => seller.id != sellerId)
          .toList();
    } on ApiException catch (error) {
      if (_isDisposed) return;
      _errorMessage = error.message;
    } catch (_) {
      if (_isDisposed) return;
      _errorMessage = 'Не удалось удалить поставщика из избранного.';
    } finally {
      _favoriteRequests.remove(sellerId);
      _notifyIfMounted();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}