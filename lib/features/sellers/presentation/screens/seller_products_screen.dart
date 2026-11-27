import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/dependencies.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../../cart/presentation/viewmodels/cart_view_model.dart';
import '../../domain/entities/product.dart';
import '../viewmodels/seller_products_view_model.dart';

class SellerProductsScreen extends ConsumerStatefulWidget {
  final int sellerId;
  final int categoryId;
  final String categoryName;
  final String? deliveryDay;

  const SellerProductsScreen({
    super.key,
    required this.sellerId,
    required this.categoryId,
    required this.categoryName,
    this.deliveryDay,
  });

  @override
  ConsumerState<SellerProductsScreen> createState() =>
      _SellerProductsScreenState();
}

class _SellerProductsScreenState
    extends ConsumerState<SellerProductsScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  late final SellerProductsParams _params;

  @override
  void initState() {
    super.initState();

    _params = SellerProductsParams(
      sellerId: widget.sellerId,
      categoryId: widget.categoryId,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref.read(sellerProductsViewModelProvider(_params))
          .loadProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel =
        ref.watch(sellerProductsViewModelProvider(_params));

    final cartViewModel = ref.watch(cartViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.categoryName,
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
            child: _buildBody(viewModel, cartViewModel),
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

  Widget _buildBody(
    SellerProductsViewModel viewModel,
    CartViewModel cartViewModel,
  ) {
    if (viewModel.isLoading &&
        viewModel.displayedProducts.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.errorMessage != null &&
        viewModel.displayedProducts.isEmpty) {
      return _buildScrollableMessage(
        icon: Icons.cloud_off_outlined,
        message: viewModel.errorMessage!,
        action: FilledButton(
          onPressed: viewModel.refresh,
          child: const Text('Повторить'),
        ),
      );
    }

    final products = viewModel.displayedProducts;

    if (products.isEmpty) {
      return RefreshIndicator(
        onRefresh: viewModel.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: 250,
              child: Center(
                child: Text(
                  viewModel.isSearching
                      ? 'Товары не найдены.'
                      : 'В этой категории пока нет товаров.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: viewModel.refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: products.length +
            (viewModel.hasNext || viewModel.isLoadingMore ? 1 : 0),
        separatorBuilder: (_, __) =>
            const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == products.length) {
            return _buildLoadMore(viewModel);
          }

          return _buildProductCard(
            products[index],
            cartViewModel,
          );
        },
      ),
    );
  }

  Widget _buildScrollableMessage({
    required IconData icon,
    required String message,
    Widget? action,
  }) {
    return RefreshIndicator(
      onRefresh: ref
          .read(sellerProductsViewModelProvider(_params))
          .refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 300,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                    ),
                    if (action != null) ...[
                      const SizedBox(height: 16),
                      action,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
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

  Widget _buildLoadMore(
    SellerProductsViewModel viewModel,
  ) {
    if (viewModel.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (viewModel.loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              viewModel.loadMoreError!,
              textAlign: TextAlign.center,
            ),
            TextButton(
              onPressed: viewModel.loadMoreProducts,
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (viewModel.hasNext) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: OutlinedButton(
            onPressed: viewModel.loadMoreProducts,
            child: const Text('Показать ещё'),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  void _addToCart(
    Product product,
    CartViewModel cartViewModel,
  ) {
    final result = cartViewModel.addProduct(product, deliveryDay: widget.deliveryDay);


    switch (result) {
      case CartAddResult.added:
        _showMessage('Товар добавлен в корзину');

      case CartAddResult.outOfStock:
        _showMessage('Товара нет в наличии');

      case CartAddResult.differentSeller:
        _showReplaceCartDialog(product, cartViewModel);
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