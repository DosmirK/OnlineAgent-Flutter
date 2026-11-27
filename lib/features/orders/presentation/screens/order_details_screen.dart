import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/dependencies.dart';
import '../../domain/entities/order.dart';

class OrderDetailsScreen extends ConsumerWidget {
  final int buyerTg;
  final int orderId;

  const OrderDetailsScreen({
    super.key,
    required this.buyerTg,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(
      orderDetailsProvider('$buyerTg:$orderId'),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Заказ №$orderId'),
      ),
      body: orderAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Не удалось загрузить заказ'),
                const SizedBox(height: 12),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    ref.invalidate(
                      orderDetailsProvider('$buyerTg:$orderId'),
                    );
                  },
                  child: const Text('Повторить'),
                ),
              ],
            ),
          ),
        ),
        data: (order) => _buildDetails(context, order),
      ),
    );
  }

  Widget _buildDetails(BuildContext context, Order order) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildStatus(order.status),
        const SizedBox(height: 20),

        _sectionTitle('Информация о заказе'),
        _infoRow('Номер заказа', '#${order.id}'),
        _infoRow('Поставщик', order.sellerName),
        _infoRow('Магазин', order.shopName),
        _infoRow('Дата', _formatDate(order.createdAt)),

        if (order.address != null && order.address!.isNotEmpty)
          _infoRow('Адрес', order.address!),

        if (order.phone != null && order.phone!.isNotEmpty)
          _infoRow('Телефон', order.phone!),

        const SizedBox(height: 24),

        _sectionTitle('Состав заказа'),

        if (order.items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'Информация о товарах отсутствует',
              style: TextStyle(color: Colors.grey),
            ),
          )
        else
          ...order.items.map(_buildProductItem),

        const Divider(height: 32),

        Row(
          children: [
            const Expanded(
              child: Text(
                'Итого',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '${order.totalAmount.toStringAsFixed(0)} сом',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatus(String status) {
    final (label, color) = _statusInfo(status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductItem(OrderItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${item.quantity} шт. × ${item.price.toStringAsFixed(0)} сом',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
                if (item.amount != null && item.amount!.isNotEmpty)
                  Text(
                    item.amount!,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${item.totalPrice.toStringAsFixed(0)} сом',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Не указана';

    final value = date.toLocal();

    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final year = value.year;
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');

    return '$day.$month.$year, $hour:$minute';
  }

  (String, Color) _statusInfo(String status) {
    switch (status) {
      case 'new':
        return ('Ожидает подтверждения', Colors.blue);
      case 'pending_payment':
        return ('Ожидает оплаты', Colors.orange);
      case 'approved':
        return ('Подтверждён', Colors.green);
      case 'rejected':
        return ('Отклонён', Colors.red);
      case 'sent_to_seller':
        return ('Передан поставщику', Colors.green);
      default:
        return ('Неизвестный статус', Colors.grey);
    }
  }
}