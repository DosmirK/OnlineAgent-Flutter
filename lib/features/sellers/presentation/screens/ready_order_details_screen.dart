import '../../../prepayment/presentation/screens/prepayment_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../orders/domain/entities/create_order_item.dart';
import '../../../orders/presentation/screens/order_result_screen.dart';
import '../../../../core/di/dependencies.dart';
import '../../domain/entities/ready_order_item.dart';
import '../viewmodels/ready_order_details_view_model.dart';

class ReadyOrderDetailsScreen extends ConsumerStatefulWidget {
  final int sellerId;
  final int buyerTg;
  final String sellerName;
  final String? deliveryDay;

  const ReadyOrderDetailsScreen({
    super.key,
    required this.sellerId,
    required this.buyerTg,
    required this.sellerName,
    this.deliveryDay,
  });

  @override
  ConsumerState<ReadyOrderDetailsScreen> createState() =>
      _ReadyOrderDetailsScreenState();
}

class _ReadyOrderDetailsScreenState
    extends ConsumerState<ReadyOrderDetailsScreen> {
  late final ReadyOrderDetailsParams _params;

  @override
  void initState() {
    super.initState();

    _params = ReadyOrderDetailsParams(
      sellerId: widget.sellerId,
      buyerTg: widget.buyerTg,
    );

    Future.microtask(() {
      if (!mounted) return;

      ref
          .read(readyOrderDetailsViewModelProvider(_params))
          .loadReadyOrder();
    });
  }

  String _formatPrice(double price) {
    if (price == price.roundToDouble()) {
      return price.toStringAsFixed(0);
    }

    return price.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(
      readyOrderDetailsViewModelProvider(_params),
    );

    final orderViewModel = ref.watch(createOrderViewModelProvider);
    final prepaymentViewModel = ref.watch(prepaymentViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Готовая заявка'),
      ),
      body: _buildBody(viewModel),
      bottomNavigationBar: !viewModel.isLoading &&
              viewModel.errorMessage == null &&
              !viewModel.isEmpty
              ? _buildBottomPanel(
                  viewModel,
                  deliveryDay: widget.deliveryDay,
                  isLoading: orderViewModel.isLoading ||
                      prepaymentViewModel.isLoading,
                )
          : null,
    );
  }

  Widget _buildBody(ReadyOrderDetailsViewModel viewModel) {
    if (viewModel.isLoading && viewModel.items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.errorMessage != null && viewModel.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 56,
              ),
              const SizedBox(height: 16),
              Text(
                viewModel.errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: viewModel.loadReadyOrder,
                child: const Text('Повторить'),
              ),
            ],
          ),
        ),
      );
    }

    if (viewModel.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 12),
              const Text(
                'Нет товаров для заказа',
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 8),
              const Text(
                'На складе нет позиций, которые требуют пополнения.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: viewModel.loadReadyOrder,
                child: const Text('Обновить'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              const Icon(Icons.store_outlined),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.sellerName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${viewModel.visibleItems.length} поз.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: viewModel.visibleItems.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = viewModel.visibleItems[index];

              return _buildItemCard(item, viewModel);
            },
          ),
        ),
      ],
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

  Widget _buildItemCard(
    ReadyOrderItem item,
    ReadyOrderDetailsViewModel viewModel,
  ) {
    final quantity = viewModel.quantityFor(item);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImage(item.image),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      if (item.amount != null && item.amount!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(item.amount!),
                        ),
                      const SizedBox(height: 6),
                      Text('${_formatPrice(item.price)} сом / шт.'),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Удалить',
                  onPressed: () {
                    viewModel.removeItem(item.productId);
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'На складе магазина: ${item.currentStock}',
              style: const TextStyle(color: Colors.grey),
            ),
            Text(
              'Минимальный запас: ${item.minimumStock}',
              style: const TextStyle(color: Colors.grey),
            ),
            Text(
              'Доступно у поставщика: ${item.stock}',
              style: const TextStyle(color: Colors.grey),
            ),
            const Divider(height: 20),
            Row(
              children: [
                const Text(
                  'Количество:',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const Spacer(),
                IconButton(
                  onPressed: quantity > 1
                      ? () => viewModel.decreaseQuantity(item)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text(
                  '$quantity',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: quantity < item.stock
                      ? () => viewModel.increaseQuantity(item)
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Сумма: ${_formatPrice(item.price * quantity)} сом',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  
  Future<void> _createOrder(
    ReadyOrderDetailsViewModel viewModel,
  ) async {
    final items = viewModel.visibleItems.map((item) {
      return CreateOrderItem(
        productId: item.productId,
        quantity: viewModel.quantityFor(item),
      );
    }).where((item) => item.quantity > 0).toList();

    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Нет товаров для оформления заказа'),
        ),
      );
      return;
    }

    final settings = await ref
        .read(prepaymentViewModelProvider)
        .loadSettings();

    if (!mounted) return;

    if (settings == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ref.read(prepaymentViewModelProvider).errorMessage ??
                'Не удалось получить настройки предоплаты',
          ),
        ),
      );
      return;
    }

    if (settings.isEnabled) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PrepaymentScreen(
            buyerTg: widget.buyerTg,
            sellerId: widget.sellerId,
            items: items,
            totalAmount: viewModel.totalPrice,
            settings: settings,
          ),
        ),
      );
      return;
    }

    final orderViewModel = ref.read(createOrderViewModelProvider);

    final success = await orderViewModel.createOrder(
      buyerTg: widget.buyerTg,
      sellerId: widget.sellerId,
      items: items,
    );

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            orderViewModel.errorMessage ?? 'Не удалось оформить заказ',
          ),
        ),
      );
      return;
    }

    final response = orderViewModel.response;

    if (response == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Сервер не вернул данные заказа'),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderResultScreen(response: response),
      ),
    );
  }

  Widget _buildBottomPanel(
    ReadyOrderDetailsViewModel viewModel, {
    required String? deliveryDay,
    required bool isLoading,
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
          mainAxisSize: MainAxisSize.min,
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
                  '${_formatPrice(viewModel.totalPrice)} сом',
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
                onPressed: isLoading ? null : () => _createOrder(viewModel),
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
}