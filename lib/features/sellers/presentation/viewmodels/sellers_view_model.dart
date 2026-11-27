import 'package:flutter/foundation.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/seller.dart';
import '../../domain/usecases/get_sellers_use_case.dart';
import '../../domain/usecases/add_favorite_use_case.dart';
import '../../domain/usecases/remove_favorite_use_case.dart';

class SellersViewModel extends ChangeNotifier {
  final GetSellersUseCase _getSellersUseCase;
  final AddFavoriteUseCase _addFavoriteUseCase;
  final RemoveFavoriteUseCase _removeFavoriteUseCase;

  SellersViewModel({
    required GetSellersUseCase getSellersUseCase,
    required AddFavoriteUseCase addFavoriteUseCase,
    required RemoveFavoriteUseCase removeFavoriteUseCase,
  })  : _getSellersUseCase = getSellersUseCase,
        _addFavoriteUseCase = addFavoriteUseCase,
        _removeFavoriteUseCase = removeFavoriteUseCase;

  List<Seller> _sellers = [];
  List<Seller> get sellers => _sellers;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  final Set<int> _favoriteRequests = {};

  bool isFavoriteProcessing(int sellerId) {
    return _favoriteRequests.contains(sellerId);
  }

  bool _disposed = false;

  List<Seller> get filteredSellers {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) return _sellers;

    return _sellers.where((seller) {
      return seller.shopName.toLowerCase().contains(query);
    }).toList();
  }

  void _notifyIfMounted() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> loadSellers() async {
    if (_isLoading || _disposed) return;

    _isLoading = true;
    _errorMessage = null;
    _notifyIfMounted();

    try {
      final result = await _getSellersUseCase();

      if (_disposed) return;

      _sellers = result;
    } on ApiException catch (error) {
      if (_disposed) return;
      _errorMessage = error.message;
    } catch (_) {
      if (_disposed) return;
      _errorMessage = 'Не удалось загрузить поставщиков.';
    } finally {
      _isLoading = false;
      _notifyIfMounted();
    }
  }

  Future<void> toggleFavorite(Seller seller) async {
    if (_disposed || _favoriteRequests.contains(seller.id)) return;

    _favoriteRequests.add(seller.id);
    _errorMessage = null;
    _notifyIfMounted();

    try {
      if (seller.isFavorite) {
        await _removeFavoriteUseCase(seller.id);
      } else {
        await _addFavoriteUseCase(seller.id);
      }

      if (_disposed) return;

      _sellers = _sellers.map((item) {
        if (item.id != seller.id) return item;

        return Seller(
          id: item.id,
          shopName: item.shopName,
          isFavorite: !item.isFavorite,
          deliveryDay: item.deliveryDay,
        );
      }).toList();
    } on ApiException catch (error) {
      if (_disposed) return;
      _errorMessage = error.message;
    } catch (_) {
      if (_disposed) return;
      _errorMessage = 'Не удалось изменить избранное.';
    } finally {
      _favoriteRequests.remove(seller.id);
      _notifyIfMounted();
    }
  }
  void search(String query) {
    if (_disposed) return;

    _searchQuery = query;
    _notifyIfMounted();
  }
}