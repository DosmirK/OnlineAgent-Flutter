import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/dependencies.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../../cart/presentation/viewmodels/cart_view_model.dart';
import '../../domain/entities/product.dart';
import '../viewmodels/seller_categories_view_model.dart';
import '../widgets/seller_card.dart';
import 'seller_products_screen.dart';

class SellerCategoriesScreen extends ConsumerStatefulWidget {
  final int sellerId;
  final String sellerName;
  final String? deliveryDay;

  const SellerCategoriesScreen({
    super.key,
    required this.sellerId,
    required this.sellerName,
    this.deliveryDay
  });

  @override
  ConsumerState<SellerCategoriesScreen> createState() =>
      _SellerCategoriesScreenState();
}

class _SellerCategoriesScreenState
    extends ConsumerState<SellerCategoriesScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref
          .read(sellerCategoriesViewModelProvider(widget.sellerId))
          .loadCategories();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(
      sellerCategoriesViewModelProvider(widget.sellerId),
    );

    final cartViewModel = ref.watch(cartViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.sellerName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          _buildCartButton(cartViewModel),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: viewModel.search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Поиск товаров...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          viewModel.search('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: viewModel.isSearching
                ? _buildSearchResults(viewModel, cartViewModel)
                : _buildCategories(viewModel),
          ),
        ],
      ),
    );
  }


  Widget _buildCartButton(CartViewModel cartViewModel) {
    return IconButton(
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const CartScreen(),
          ),
        );
      },
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.shopping_cart_outlined),
          if (cartViewModel.items.isNotEmpty)
            Positioned(
              right: -7,
              top: -7,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                child: Text(
                  '${cartViewModel.items.length}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }


  Widget _buildCategories(
    SellerCategoriesViewModel viewModel,
  ) {
    if (viewModel.isLoadingCategories &&
        viewModel.categories.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.categoriesError != null &&
        viewModel.categories.isEmpty) {
      return _buildError(
        message: 'Не удалось загрузить категории.',
        onRetry: viewModel.loadCategories,
      );
    }

    final categories = viewModel.categories;

    if (categories.isEmpty) {
      return RefreshIndicator(
        onRefresh: viewModel.loadCategories,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(
              height: 250,
              child: Center(
                child: Text(
                  'У поставщика пока нет категорий.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: viewModel.loadCategories,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: categories.length,
        separatorBuilder: (_, __) =>
            const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final category = categories[index];

          return SellerCard(
            sellerName: category.name,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SellerProductsScreen(
                    sellerId: widget.sellerId,
                    categoryId: category.id,
                    categoryName: category.name,
                    deliveryDay: widget.deliveryDay,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }


  Widget _buildSearchResults(
    SellerCategoriesViewModel viewModel,
    CartViewModel cartViewModel,
  ) {
    if (viewModel.isLoadingSearch &&
        viewModel.searchResults.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.searchError != null &&
        viewModel.searchResults.isEmpty) {
      return _buildError(
        message: 'Ошибка поиска товаров.',
        onRetry: viewModel.retrySearch,
      );
    }

    final products = viewModel.searchResults;

    if (products.isEmpty) {
      return RefreshIndicator(
        onRefresh: viewModel.retrySearch,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(
              height: 250,
              child: Center(
                child: Text('Товары не найдены.'),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: viewModel.retrySearch,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: products.length,
        separatorBuilder: (_, __) =>
            const SizedBox(height: 10),
        itemBuilder: (context, index) {
          return _buildProductCard(
            products[index],
            cartViewModel,
          );
        },
      ),
    );
  }


  Widget _buildProductCard(
    Product product,
    CartViewModel cartViewModel,
  ) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductImage(product),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (product.categoryName != null &&
                      product.categoryName!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      product.categoryName!,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  if (product.amount != null &&
                      product.amount!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      product.amount!,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    'Остаток: ${product.stock}',
                    style: TextStyle(
                      color: product.stock > 0
                          ? Colors.green.shade700
                          : Colors.red,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_formatPrice(product.price)} сом',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: product.stock > 0
                          ? () => _addToCart(
                                product,
                                cartViewModel,
                              )
                          : null,
                      icon: const Icon(
                        Icons.add_shopping_cart,
                        size: 18,
                      ),
                      label: const Text('Добавить в корзину'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(Product product) {
    final image = product.image;

    if (image == null || image.isEmpty) {
      return _imagePlaceholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        image,
        width: 90,
        height: 90,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imagePlaceholder(),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.inventory_2_outlined,
        size: 32,
        color: Colors.grey,
      ),
    );
  }


  void _addToCart(
    Product product,
    CartViewModel cartViewModel,
  ) {
    final result = cartViewModel.addProduct(product, deliveryDay: widget.deliveryDay);

    switch (result) {
      case CartAddResult.added:
        _showMessage('Товар добавлен в корзину');
        break;

      case CartAddResult.outOfStock:
        _showMessage('Товара нет в наличии');
        break;

      case CartAddResult.differentSeller:
        _showReplaceCartDialog(product, cartViewModel);
        break;
    }
  }

  void _showReplaceCartDialog(
    Product product,
    CartViewModel cartViewModel,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Заменить корзину?'),
          content: const Text(
            'В корзине уже есть товары другого поставщика. '
            'Если продолжить, текущая корзина будет очищена.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();

                cartViewModel.clearCart();
                cartViewModel.addProduct(product,deliveryDay: widget.deliveryDay);

                _showMessage('Товар добавлен в корзину');
              },
              child: const Text('Заменить'),
            ),
          ],
        );
      },
    );
  }


  Widget _buildError({
    required String message,
    required Future<void> Function() onRetry,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }


  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  String _formatPrice(double price) {
    if (price == price.roundToDouble()) {
      return price.toStringAsFixed(0);
    }

    return price.toStringAsFixed(2);
  }
}