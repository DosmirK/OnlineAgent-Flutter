import 'dart:async';
import 'package:flutter/foundation.dart' hide Category;
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_seller_categories_use_case.dart';
import '../../domain/usecases/search_seller_products_use_case.dart';

class SellerCategoriesViewModel extends ChangeNotifier {
  final GetSellerCategoriesUseCase _getCategoriesUseCase;
  final SearchSellerProductsUseCase _searchProductsUseCase;

  final int sellerId;

  SellerCategoriesViewModel({
    required GetSellerCategoriesUseCase getCategoriesUseCase,
    required SearchSellerProductsUseCase searchProductsUseCase,
    required this.sellerId,
  }) : _getCategoriesUseCase = getCategoriesUseCase,
       _searchProductsUseCase = searchProductsUseCase;

  Timer? _searchTimer;
  int _searchRequestId = 0;
  bool _disposed = false;

  List<Category> _categories = [];
  List<Category> get categories => _categories;

  List<Product> _searchResults = [];
  List<Product> get searchResults => _searchResults;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  bool _isLoadingCategories = false;
  bool get isLoadingCategories => _isLoadingCategories;

  bool _isSearching = false;
  bool get isSearching => _isSearching;

  bool _isLoadingSearch = false;
  bool get isLoadingSearch => _isLoadingSearch;

  String? _categoriesError;
  String? get categoriesError => _categoriesError;

  String? _searchError;
  String? get searchError => _searchError;

  void _notifyIfMounted() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _searchTimer?.cancel();
    _searchRequestId++;
    super.dispose();
  }

  Future<void> loadCategories() async {
    if (_isLoadingCategories || _disposed) return;

    _isLoadingCategories = true;
    _categoriesError = null;
    _notifyIfMounted();

    try {
      final result = await _getCategoriesUseCase(sellerId);

      if (_disposed) return;

      _categories = result;
    } on ApiException catch (error) {
      if (_disposed) return;
      _categoriesError = error.message;
    } catch (_) {
      if (_disposed) return;
      _categoriesError = 'Не удалось загрузить категории.';
    } finally {
      _isLoadingCategories = false;
      _notifyIfMounted();
    }
  }

  void search(String value) {
    if (_disposed) return;

    _searchTimer?.cancel();

    final requestId = ++_searchRequestId;
    final query = value.trim();

    _searchQuery = query;

    if (query.isEmpty) {
      _isSearching = false;
      _isLoadingSearch = false;
      _searchResults = [];
      _searchError = null;
      _notifyIfMounted();
      return;
    }

    _isSearching = true;
    _isLoadingSearch = true;
    _searchError = null;
    _searchResults = [];
    _notifyIfMounted();

    _searchTimer = Timer(
      const Duration(milliseconds: 400),
      () => _performSearch(query, requestId),
    );
  }

  Future<void> _performSearch(String query, int requestId) async {
    try {
      final result = await _searchProductsUseCase(
        sellerId: sellerId,
        search: query,
      );

      if (_disposed || requestId != _searchRequestId) return;

      _searchResults = result.products;
      _searchError = null;
    } on ApiException catch (error) {
      if (_disposed || requestId != _searchRequestId) return;
      _searchError = error.message;
    } catch (_) {
      if (_disposed || requestId != _searchRequestId) return;
      _searchError = 'Ошибка поиска товаров.';
    } finally {
      if (!_disposed && requestId == _searchRequestId) {
        _isLoadingSearch = false;
        _notifyIfMounted();
      }
    }
  }

  Future<void> retrySearch() async {
    if (_searchQuery.isEmpty || _disposed) return;

    _searchTimer?.cancel();

    final requestId = ++_searchRequestId;

    _isLoadingSearch = true;
    _searchError = null;
    _notifyIfMounted();

    await _performSearch(_searchQuery, requestId);
  }
}