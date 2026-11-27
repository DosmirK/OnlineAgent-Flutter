import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/dependencies.dart';
import '../../domain/entities/warehouse_product.dart';
import '../viewmodels/warehouse_view_model.dart';

class WarehouseScreen extends ConsumerStatefulWidget {
  final int buyerTg;

  const WarehouseScreen({
    super.key,
    required this.buyerTg,
  });

  @override
  ConsumerState<WarehouseScreen> createState() =>
      _WarehouseScreenState();
}

class _WarehouseScreenState extends ConsumerState<WarehouseScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      if (!mounted) return;

      ref
          .read(warehouseViewModelProvider(widget.buyerTg))
          .loadWarehouse();
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(
      warehouseViewModelProvider(widget.buyerTg),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Склад'),
      ),
      body: _buildBody(viewModel),
    );
  }

  Widget _buildBody(WarehouseViewModel viewModel) {
    if (viewModel.isLoading && viewModel.products.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.errorMessage != null &&
        viewModel.products.isEmpty) {
      return _buildError(viewModel);
    }

    if (viewModel.products.isEmpty) {
      return RefreshIndicator(
        onRefresh: viewModel.loadWarehouse,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 140),
            Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Center(
              child: Text(
                'Склад пока пуст',
                style: TextStyle(fontSize: 18),
              ),
            ),
            SizedBox(height: 8),
            Center(
              child: Text(
                'Добавленные товары появятся здесь.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: viewModel.loadWarehouse,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (viewModel.isLoading)
            const LinearProgressIndicator(),
          if (viewModel.actionError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                viewModel.actionError!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ...viewModel.products.map(
            (product) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildProductCard(product, viewModel),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(
    WarehouseProduct product,
    WarehouseViewModel viewModel,
  ) {
    final isUpdating = viewModel.isUpdating(product.productId);
    final isDeleting = viewModel.isDeleting(product.productId);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProductImage(product.image),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (product.amount != null &&
                          product.amount!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            product.amount!,
                            style: const TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      Text(
                        '${product.price.toStringAsFixed(2)} сом',
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Удалить со склада',
                  onPressed: isDeleting || isUpdating
                      ? null
                      : () => _confirmDelete(product, viewModel),
                  icon: isDeleting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: _stockValue(
                    'Текущий остаток',
                    product.currentStock,
                  ),
                ),
                Expanded(
                  child: _stockValue(
                    'Норма остатка',
                    product.minimumStock,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: isUpdating || isDeleting
                    ? null
                    : () => _showEditDialog(product, viewModel),
                icon: const Icon(Icons.edit_outlined),
                label: Text(
                  isUpdating ? 'Сохранение...' : 'Изменить остатки',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return _imagePlaceholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 100,
        height: 100,
        child: Image.network(
          imageUrl,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _imagePlaceholder(),
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;

            return const SizedBox(
              width: 100,
              height: 100,
              child: Center(
                child: CircularProgressIndicator(),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.inventory_2_outlined,
        size: 40,
        color: Colors.grey,
      ),
    );
  }

  Widget _stockValue(String title, int value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$value шт.',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Future<void> _showEditDialog(
    WarehouseProduct product,
    WarehouseViewModel viewModel,
  ) async {
    final formKey = GlobalKey<FormState>();

    final currentStockController = TextEditingController(
      text: product.currentStock.toString(),
    );

    final minimumStockController = TextEditingController(
      text: product.minimumStock.toString(),
    );

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(product.name),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: currentStockController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Текущий остаток',
                    suffixText: 'шт.',
                  ),
                  validator: _validateStock,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: minimumStockController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Норма остатка',
                    suffixText: 'шт.',
                  ),
                  validator: _validateStock,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );

    if (result == true && mounted) {
      final success = await viewModel.updateProduct(
        productId: product.productId,
        currentStock: int.parse(currentStockController.text),
        minimumStock: int.parse(minimumStockController.text),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Остатки обновлены.'
                : viewModel.actionError ?? 'Не удалось обновить остатки.',
          ),
        ),
      );
    }

    currentStockController.dispose();
    minimumStockController.dispose();
  }

  String? _validateStock(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Введите количество';
    }

    final number = int.tryParse(value);

    if (number == null || number < 0) {
      return 'Введите неотрицательное целое число';
    }

    return null;
  }

  Future<void> _confirmDelete(
    WarehouseProduct product,
    WarehouseViewModel viewModel,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Удалить товар?'),
          content: Text(
            '«${product.name}» будет удалён из склада магазина.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final success = await viewModel.deleteProduct(product.productId);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Товар удалён со склада.'
              : viewModel.actionError ?? 'Не удалось удалить товар.',
        ),
      ),
    );
  }

  Widget _buildError(WarehouseViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            Text(
              viewModel.errorMessage ?? 'Ошибка загрузки склада.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: viewModel.loadWarehouse,
              child: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }
}