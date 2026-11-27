import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../prepayment/presentation/screens/prepayment_screen.dart';
import '../../../../core/di/dependencies.dart';
import '../../../orders/domain/entities/create_order_item.dart';
import '../../../orders/presentation/screens/order_result_screen.dart';
import '../viewmodels/cart_view_model.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  String _formatPrice(double price) {
    if (price == price.roundToDouble()) {
      return price.toStringAsFixed(0);
    }
    return price.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartViewModelProvider);
    final buyerTgAsync = ref.watch(buyerTgProvider);
    final orderViewModel = ref.watch(createOrderViewModelProvider);
    final prepaymentViewModel = ref.watch(prepaymentViewModelProvider);

    final canOrder = buyerTgAsync.hasValue &&
        buyerTgAsync.value != null &&
        !orderViewModel.isLoading &&
        !prepaymentViewModel.isLoading &&
        !cart.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Корзина'),
        actions: [
          if (!cart.isEmpty)
            IconButton(
              tooltip: 'Очистить корзину',
              icon: const Icon(Icons.delete_outline),
              onPressed: orderViewModel.isLoading
                  ? null
                  : () => _showClearDialog(context, ref),
            ),
        ],
      ),
      body: cart.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Корзина пуста',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      final product = item.product;

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildImage(product.image),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                    if (product.amount != null &&
                                        product.amount!.isNotEmpty)
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(top: 4),
                                        child: Text(product.amount!),
                                      ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${_formatPrice(product.price)} сом',
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: orderViewModel.isLoading
                                              ? null
                                              : () {
                                                  ref
                                                      .read(
                                                        cartViewModelProvider
                                                            .notifier,
                                                      )
                                                      .decreaseQuantity(
                                                        product.id,
                                                      );
                                                },
                                          icon: const Icon(
                                            Icons.remove_circle_outline,
                                          ),
                                        ),
                                        Text(
                                          '${item.quantity}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        IconButton(
                                          onPressed:
                                              !orderViewModel.isLoading &&
                                                      item.quantity <
                                                          product.stock
                                                  ? () {
                                                      ref
                                                          .read(
                                                            cartViewModelProvider
                                                                .notifier,
                                                          )
                                                          .increaseQuantity(
                                                            product.id,
                                                          );
                                                    }
                                                  : null,
                                          icon: const Icon(
                                            Icons.add_circle_outline,
                                          ),
                                        ),
                                        const Spacer(),
                                        IconButton(
                                          tooltip: 'Удалить',
                                          onPressed:
                                              orderViewModel.isLoading
                                                  ? null
                                                  : () {
                                                      ref
                                                          .read(
                                                            cartViewModelProvider
                                                                .notifier,
                                                          )
                                                          .removeProduct(
                                                            product.id,
                                                          );
                                                    },
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      'Сумма: ${_formatPrice(item.totalPrice)} сом',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                _buildBottomPanel(
                  context: context,
                  totalPrice: cart.totalPrice,
                  deliveryDay: cart.deliveryDay,
                  isLoading: orderViewModel.isLoading ||
                      prepaymentViewModel.isLoading,
                  canOrder: canOrder,
                  onOrder: canOrder
                      ? () => _createOrder(context, ref)
                      : null,
                ),
              ],
            ),
    );
  }

  
  Future<void> _createOrder(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final cart = ref.read(cartViewModelProvider);

    final buyerTg = await ref.read(buyerTgProvider.future);

    if (!context.mounted) return;

    if (buyerTg == null) {
      _showMessage(context, 'Не удалось определить аккаунт магазина');
      return;
    }

    final sellerId = cart.sellerId;

    if (sellerId == null || cart.isEmpty) {
      _showMessage(context, 'Корзина пуста или не выбран поставщик');
      return;
    }

    final items = cart.items.map((item) {
      return CreateOrderItem(
        productId: item.product.id,
        quantity: item.quantity,
      );
    }).toList();

    final settings = await ref
        .read(prepaymentViewModelProvider)
        .loadSettings();

    if (!context.mounted) return;

    if (settings == null) {
      _showMessage(
        context,
        ref.read(prepaymentViewModelProvider).errorMessage ??
            'Не удалось получить настройки предоплаты',
      );
      return;
    }

    if (settings.isEnabled) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PrepaymentScreen(
            buyerTg: buyerTg,
            sellerId: sellerId,
            items: items,
            totalAmount: cart.totalPrice,
            settings: settings,
            onOrderCreated: () {
              ref.read(cartViewModelProvider.notifier).clearCart();
            },
          ),
        ),
      );
      return;
    }

    final viewModel = ref.read(createOrderViewModelProvider);

    final success = await viewModel.createOrder(
      buyerTg: buyerTg,
      sellerId: sellerId,
      items: items,
    );

    if (!context.mounted) return;

    if (!success) {
      _showMessage(
        context,
        viewModel.errorMessage ?? 'Не удалось оформить заказ',
      );
      return;
    }

    final response = viewModel.response;

    if (response == null) {
      _showMessage(context, 'Сервер не вернул данные заказа');
      return;
    }

    ref.read(cartViewModelProvider.notifier).clearCart();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderResultScreen(response: response),
      ),
    );
  }

  Widget _buildImage(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return _imagePlaceholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        imageUrl,
        width: 90,
        height: 90,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imagePlaceholder(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;

          return SizedBox(
            width: 90,
            height: 90,
            child: Center(
              child: CircularProgressIndicator(
                value: progress.expectedTotalBytes != null
                    ? progress.cumulativeBytesLoaded /
                        progress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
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

  Widget _buildBottomPanel({
    required BuildContext context,
    required double totalPrice,
    required String? deliveryDay,
    required bool isLoading,
    required bool canOrder,
    required VoidCallback? onOrder,
  }) {
      return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (deliveryDay != null && deliveryDay.trim().isNotEmpty) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Доставка: ${deliveryDay.trim()}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                const Text(
                  'Итого:',
                  style: TextStyle(fontSize: 18),
                ),
                Text(
                  '${_formatPrice(totalPrice)} сом',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onOrder,
                child: isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Заказать'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showClearDialog(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Очистить корзину?'),
          content: const Text(
            'Все товары будут удалены из корзины.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () {
                ref.read(cartViewModelProvider.notifier).clearCart();
                Navigator.pop(dialogContext);
              },
              child: const Text('Очистить'),
            ),
          ],
        );
      },
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}