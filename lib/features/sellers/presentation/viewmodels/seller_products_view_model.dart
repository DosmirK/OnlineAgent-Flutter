import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_category_products_use_case.dart';
import '../../domain/usecases/search_category_products_use_case.dart';

class SellerProductsParams {
  final int sellerId;
  final int categoryId;

  const SellerProductsParams({
    required this.sellerId,
    required this.categoryId,
  });

  @override
  bool operator ==(Object other) {
    return other is SellerProductsParams &&
        other.sellerId == sellerId &&
        other.categoryId == categoryId;
  }

  @override
  int get hashCode => Object.hash(sellerId, categoryId);
}

class SellerProductsViewModel extends ChangeNotifier {
  final GetCategoryProductsUseCase _getProductsUseCase;
  final SearchCategoryProductsUseCase _searchProductsUseCase;

  final int sellerId;
  final int categoryId;

  SellerProductsViewModel({
    required GetCategoryProductsUseCase getProductsUseCase,
    required SearchCategoryProductsUseCase searchProductsUseCase,
    required this.sellerId,
    required this.categoryId,
  })  : _getProductsUseCase = getProductsUseCase,
        _searchProductsUseCase = searchProductsUseCase;

  List<Product> _products = [];
  List<Product> get products => _products;

  List<Product> _searchResults = [];
  List<Product> get searchResults => _searchResults;

  List<Product> get displayedProducts {
    return isSearching ? _searchResults : _products;
  }

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  bool get isSearching => _searchQuery.isNotEmpty;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  bool _hasNext = false;
  bool get hasNext => _hasNext;

  int _currentPage = 1;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _loadMoreError;
  String? get loadMoreError => _loadMoreError;

  Timer? _debounce;

  bool _disposed = false;

  int _requestId = 0;

  void _notifyIfMounted() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    _requestId++;
    super.dispose();
  }

  Future<void> loadProducts() async {
    if (_disposed) return;

    _debounce?.cancel();
    _searchQuery = '';

    await _loadRegularProducts();
  }

  Future<void> _loadRegularProducts() async {
    if (_isLoading || _isLoadingMore || _disposed) return;

    final requestId = ++_requestId;

    _isLoading = true;
    _errorMessage = null;
    _loadMoreError = null;
    _currentPage = 1;
    _hasNext = false;
    _products = [];

    _notifyIfMounted();

    try {
      final result = await _getProductsUseCase(
        sellerId: sellerId,
        categoryId: categoryId,
        page: 1,
        limit: 20,
      );

      if (_disposed || requestId != _requestId) return;

      _products = result.products;
      _hasNext = result.hasNext;
      _currentPage = result.page;
    } on ApiException catch (error) {
      if (_disposed || requestId != _requestId) return;
      _errorMessage = error.message;
    } catch (_) {
      if (_disposed || requestId != _requestId) return;
      _errorMessage = 'Не удалось загрузить товары.';
    } finally {
      if (!_disposed && requestId == _requestId) {
        _isLoading = false;
        _notifyIfMounted();
      }
    }
  }

  void search(String value) {
    if (_disposed) return;

    _searchQuery = value.trim();

    _debounce?.cancel();

    if (_searchQuery.isEmpty) {
      _requestId++;
      _isLoading = false;
      _isLoadingMore = false;
      _searchResults = [];
      _errorMessage = null;
      _loadMoreError = null;
      _hasNext = false;

      _notifyIfMounted();

      _loadRegularProducts();
      return;
    }

    _searchResults = [];
    _currentPage = 1;
    _hasNext = false;
    _errorMessage = null;
    _loadMoreError = null;

    _notifyIfMounted();

    _debounce = Timer(
      const Duration(milliseconds: 400),
      () {
        _performSearch(page: 1, reset: true);
      },
    );
  }

  Future<void> _performSearch({
    required int page,
    required bool reset,
  }) async {
    if (_disposed || !isSearching) return;
    if (_isLoadingMore) return;

    final query = _searchQuery;
    final requestId = ++_requestId;

    if (reset) {
      _isLoading = true;
      _searchResults = [];
      _currentPage = 1;
      _hasNext = false;
      _errorMessage = null;
    } else {
      _isLoadingMore = true;
      _loadMoreError = null;
    }

    _notifyIfMounted();

    try {
      final result = await _searchProductsUseCase(
        sellerId: sellerId,
        categoryId: categoryId,
        search: query,
        page: page,
        limit: 20,
      );

      if (_disposed ||
          requestId != _requestId ||
          query != _searchQuery) {
        return;
      }

      if (reset) {
        _searchResults = result.products;
      } else {
        _searchResults = [
          ..._searchResults,
          ...result.products,
        ];
      }

      _currentPage = result.page;
      _hasNext = result.hasNext;
    } on ApiException catch (error) {
      if (_disposed || requestId != _requestId) return;

      if (reset) {
        _errorMessage = error.message;
      } else {
        _loadMoreError = error.message;
      }
    } catch (_) {
      if (_disposed || requestId != _requestId) return;

      if (reset) {
        _errorMessage = 'Не удалось выполнить поиск.';
      } else {
        _loadMoreError = 'Не удалось загрузить следующие результаты.';
      }
    } finally {
      if (!_disposed && requestId == _requestId) {
        _isLoading = false;
        _isLoadingMore = false;
        _notifyIfMounted();
      }
    }
  }

  Future<void> loadMoreProducts() async {
    if (_isLoading ||
        _isLoadingMore ||
        !_hasNext ||
        _disposed) {
      return;
    }

    final nextPage = _currentPage + 1;

    if (isSearching) {
      await _performSearch(
        page: nextPage,
        reset: false,
      );
      return;
    }

    await _loadMoreRegularProducts(nextPage);
  }

  Future<void> _loadMoreRegularProducts(int nextPage) async {
    if (_isLoading || _isLoadingMore || _disposed) return;

    final requestId = ++_requestId;

    _isLoadingMore = true;
    _loadMoreError = null;

    _notifyIfMounted();

    try {
      final result = await _getProductsUseCase(
        sellerId: sellerId,
        categoryId: categoryId,
        page: nextPage,
        limit: 20,
      );

      if (_disposed || requestId != _requestId) return;

      _products = [
        ..._products,
        ...result.products,
      ];

      _currentPage = result.page;
      _hasNext = result.hasNext;
    } on ApiException catch (error) {
      if (_disposed || requestId != _requestId) return;
      _loadMoreError = error.message;
    } catch (_) {
      if (_disposed || requestId != _requestId) return;
      _loadMoreError = 'Не удалось загрузить следующие товары.';
    } finally {
      if (!_disposed && requestId == _requestId) {
        _isLoadingMore = false;
        _notifyIfMounted();
      }
    }
  }

  Future<void> refresh() async {
    if (_disposed) return;

    _debounce?.cancel();

    if (isSearching) {
      await _performSearch(
        page: 1,
        reset: true,
      );
    } else {
      await _loadRegularProducts();
    }
  }

  Future<void> retrySearch() async {
    if (_disposed || !isSearching) return;

    _debounce?.cancel();

    await _performSearch(
      page: 1,
      reset: true,
    );
  }
}