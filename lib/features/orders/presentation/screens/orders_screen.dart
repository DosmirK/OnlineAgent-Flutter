import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/orders_view_model.dart';
import '../../../../core/di/dependencies.dart';
import '../widgets/order_card.dart';
import 'order_details_screen.dart';

class OrdersScreen extends ConsumerWidget {
  final int buyerTg;

  const OrdersScreen({
    super.key,
    required this.buyerTg,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(
      ordersViewModelProvider(buyerTg),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои заказы'),
      ),
      body: _buildBody(context, ref, viewModel),
    );
  }

  Widget _buildBody(
  BuildContext context,
  WidgetRef ref,
  OrdersViewModel viewModel,
  ){
    if (viewModel.isLoading && viewModel.orders.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.error != null && viewModel.orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 48,
                color: Colors.grey,
              ),
              const SizedBox(height: 12),
              const Text(
                'Не удалось загрузить заказы',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                viewModel.error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: viewModel.loadOrders,
                child: const Text('Повторить'),
              ),
            ],
          ),
        ),
      );
    }

    if (viewModel.orders.isEmpty) {
      return RefreshIndicator(
        onRefresh: viewModel.loadOrders,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 140),
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Center(
              child: Text(
                'У вас пока нет заказов',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: viewModel.loadOrders,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Всего заказов: ${viewModel.orders.length}',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 14),
          ...viewModel.orders.map(
            (order) => OrderCard(
              order: order,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => OrderDetailsScreen(
                      buyerTg: buyerTg,
                      orderId: order.id,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}