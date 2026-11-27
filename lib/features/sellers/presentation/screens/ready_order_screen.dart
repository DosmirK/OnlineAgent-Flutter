import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/dependencies.dart';
import '../../domain/entities/seller.dart';
import '../viewmodels/ready_order_view_model.dart';
import '../widgets/seller_card.dart';
import '../../../warehouse/presentation/screens/warehouse_screen.dart';
import 'ready_order_details_screen.dart';

class ReadyOrderScreen extends ConsumerStatefulWidget {
  final int buyerTg;

  const ReadyOrderScreen({
    super.key,
    required this.buyerTg,
  });

  @override
  ConsumerState<ReadyOrderScreen> createState() =>
      _ReadyOrderScreenState();
}

class _ReadyOrderScreenState extends ConsumerState<ReadyOrderScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      if (!mounted) return;

      ref.read(readyOrderViewModelProvider).loadSellers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(readyOrderViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Избранные'),
      ),
      body: _buildBody(viewModel),
    );
  }

  void _showSellerActions(Seller seller) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(seller.shopName),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Выберите действие:'),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(dialogContext);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WarehouseScreen(
                          buyerTg: widget.buyerTg,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.inventory_2_outlined),
                  label: const Text('Проверить склад'),
                ),
              ),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(dialogContext);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => ReadyOrderDetailsScreen(
                          sellerId: seller.id,
                          buyerTg: widget.buyerTg,
                          sellerName: seller.shopName,
                          deliveryDay: seller.deliveryDay,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: const Text('Сформировать заявку'),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Отмена'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBody(ReadyOrderViewModel viewModel) {
    if (viewModel.isLoading && viewModel.sellers.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.errorMessage != null &&
        viewModel.sellers.isEmpty) {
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
                onPressed: viewModel.loadSellers,
                child: const Text('Повторить'),
              ),
            ],
          ),
        ),
      );
    }

    if (viewModel.sellers.isEmpty) {
      return RefreshIndicator(
        onRefresh: viewModel.loadSellers,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(
              height: 250,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Здесь пока нет избранных поставщиков.\n'
                    'Добавьте их с помощью сердца в списке фирм.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: viewModel.loadSellers,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: viewModel.sellers.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final seller = viewModel.sellers[index];

          return SellerCard(
            sellerName: seller.shopName,
            deliveryDay: seller.deliveryDay,
            isFavorite: true,
            isFavoriteProcessing:
                viewModel.isFavoriteProcessing(seller.id),
            onFavoriteTap: () async {
              await viewModel.removeFavorite(seller.id);

              if (!mounted) return;

              if (viewModel.errorMessage == null) {
                ref.read(sellersViewModelProvider).loadSellers();
              }
            },
            onTap: () {
              _showSellerActions(seller);
            },
          );
        },
      ),
    );
  }
}