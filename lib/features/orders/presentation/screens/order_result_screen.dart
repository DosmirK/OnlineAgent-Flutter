import 'package:flutter/material.dart';

class OrderResultScreen extends StatelessWidget {
  final Map<String, dynamic> response;

  const OrderResultScreen({
    super.key,
    required this.response,
  });

  bool get _requiresPrepayment {
    final prepayment = response['prepayment'];

    if (prepayment is! Map) return false;

    return prepayment['is_required'] == true;
  }

  @override
  Widget build(BuildContext context) {
    final orderId = response['order_id'];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Результат заказа'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _requiresPrepayment
                            ? Icons.hourglass_top_rounded
                            : Icons.check_circle_outline,
                        size: 72,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _requiresPrepayment
                            ? 'Ожидает проверки оплаты'
                            : 'Заказ оформлен',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Заказ №${orderId ?? "—"}',
                        style: TextStyle(
                          fontSize: 15,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          _requiresPrepayment
                              ? 'Заявка отправлена администратору. '
                                  'Ожидайте проверки поступления оплаты.'
                              : 'Заявка отправлена на обработку. '
                                  'Ожидайте подтверждения.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).popUntil(
                      (route) => route.isFirst,
                    );
                  },
                  child: const Text(
                    'Завершить',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}