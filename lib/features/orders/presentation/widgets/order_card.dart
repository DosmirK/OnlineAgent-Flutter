import 'package:flutter/material.dart';

import '../../domain/entities/order.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;

  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
  });

  String get statusText {
    switch (order.status) {
      case 'new':
        return 'Ожидает подтверждения';

      case 'pending_payment':
        return 'Ожидает оплаты';

      case 'approved':
        return 'Подтверждён';

      case 'rejected':
        return 'Отклонён';

      case 'sent_to_seller':
        return 'Передан поставщику';

      case 'in_transit':
        return 'В пути';

      case 'delivered':
        return 'Доставлен';

      case 'delivery_failed':
        return 'Отказ';

      case 'consignment':
        return 'Консигнация';

      default:
        return 'Неизвестный статус (${order.status})';
    }
  }

  Color get statusColor {
    switch (order.status) {
      case 'new':
      case 'in_transit':
        return Colors.blue;
      case 'pending_payment':
        return Colors.orange;
      case 'approved':
      case 'sent_to_seller':
      case 'delivered':
      case 'consignment':
        return Colors.green;
      case 'rejected':
      case 'delivery_failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }


  String get formattedDate {
    final date = order.createdAt;
    if (date == null) return 'Дата неизвестна';

    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$day.$month.$year, $hour:$minute';
  }

  String get formattedAmount {
    return '${order.totalAmount.toStringAsFixed(0)} сом';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Заказ №${order.id}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right,
                    color: Colors.grey.shade600,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                order.sellerName,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                formattedDate,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formattedAmount,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}