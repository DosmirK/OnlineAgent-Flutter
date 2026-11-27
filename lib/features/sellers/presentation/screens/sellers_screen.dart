import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/dependencies.dart';
import '../viewmodels/sellers_view_model.dart';
import '../widgets/seller_card.dart';
import 'seller_categories_screen.dart';

class SellersScreen extends ConsumerStatefulWidget {
  const SellersScreen({super.key});

  @override
  ConsumerState<SellersScreen> createState() => _SellersScreenState();
}

class _SellersScreenState extends ConsumerState<SellersScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref.read(sellersViewModelProvider).loadSellers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(sellersViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Список фирм'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: viewModel.search,
              decoration: InputDecoration(
                hintText: 'Поиск фирмы...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: viewModel.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          viewModel.search('');
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: _buildBody(viewModel),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(SellersViewModel viewModel) {
    if (viewModel.isLoading && viewModel.sellers.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.errorMessage != null &&
        viewModel.sellers.isEmpty) {
      return _buildMessage(
        icon: Icons.cloud_off_outlined,
        message: viewModel.errorMessage!,
        action: FilledButton(
          onPressed: viewModel.loadSellers,
          child: const Text('Повторить'),
        ),
      );
    }

    final sellers = viewModel.filteredSellers;

    if (sellers.isEmpty) {
      return RefreshIndicator(
        onRefresh: viewModel.loadSellers,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: 250,
              child: Center(
                child: Text(
                  viewModel.searchQuery.isEmpty
                      ? 'Пока нет доступных поставщиков.'
                      : 'Фирмы не найдены.',
                  textAlign: TextAlign.center,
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
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: sellers.length,
        separatorBuilder: (_, __) =>
            const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final seller = sellers[index];


          return SellerCard(
            sellerName: seller.shopName,
            deliveryDay: seller.deliveryDay,
            isFavorite: seller.isFavorite,
            isFavoriteProcessing:
                viewModel.isFavoriteProcessing(seller.id),
            onFavoriteTap: () {
              viewModel.toggleFavorite(seller);
            },
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SellerCategoriesScreen(
                    sellerId: seller.id,
                    sellerName: seller.shopName,
                    deliveryDay: seller.deliveryDay,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String message,
    Widget? action,
  }) {
    return Center(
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
    );
  }
}