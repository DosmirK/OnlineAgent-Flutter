import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/di/dependencies.dart';
import '../../../orders/domain/entities/create_order_item.dart';
import '../../../orders/presentation/screens/order_result_screen.dart';
import '../../domain/entities/prepayment_settings.dart';

class PrepaymentScreen extends ConsumerStatefulWidget {
  final int buyerTg;
  final int sellerId;
  final List<CreateOrderItem> items;
  final double totalAmount;
  final PrepaymentSettings settings;
  final VoidCallback? onOrderCreated;

  const PrepaymentScreen({
    super.key,
    required this.buyerTg,
    required this.sellerId,
    required this.items,
    required this.totalAmount,
    required this.settings,
    this.onOrderCreated,
  });

  @override
  ConsumerState<PrepaymentScreen> createState() =>
      _PrepaymentScreenState();
}

class _PrepaymentScreenState extends ConsumerState<PrepaymentScreen> {
  bool _isSubmitting = false;
  bool _orderCreated = false;

  double get _prepaymentAmount =>
      widget.totalAmount * widget.settings.prepaymentPercent / 100;

  String _formatPrice(double price) {
    if (price == price.roundToDouble()) {
      return price.toStringAsFixed(0);
    }
    return price.toStringAsFixed(2);
  }

  Future<void> _confirmPayment() async {
    if (_isSubmitting || _orderCreated) return;

    setState(() {
      _isSubmitting = true;
    });

    final orderViewModel = ref.read(createOrderViewModelProvider);

    final success = await orderViewModel.createOrder(
      buyerTg: widget.buyerTg,
      sellerId: widget.sellerId,
      items: widget.items,
    );

    if (!mounted) return;

    if (!success) {
      setState(() {
        _isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            orderViewModel.errorMessage ?? 'Не удалось отправить заявку',
          ),
        ),
      );
      return;
    }

    setState(() {
      _orderCreated = true;
    });

    final response = orderViewModel.response;

    if (response == null) {
      setState(() {
        _isSubmitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Заказ создан, но сервер не вернул его данные'),
        ),
      );
      return;
    }

    widget.onOrderCreated?.call();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => OrderResultScreen(response: response),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Реквизиты для оплаты:'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Для оформления заказа необходимо внести предоплату.',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 24),

                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 480,
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(
                            20,
                            22,
                            20,
                            18,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.divider,
                            ),
                          ),
                          child: Column(
                            children: [
                              if (settings.paymentDetails != null &&
                                  settings.paymentDetails!.isNotEmpty) ...[
                                Text(
                                  settings.paymentDetails!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.navy,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 18),
                              ],

                              if (settings.qrCodeUrl != null &&
                                  settings.qrCodeUrl!.isNotEmpty)
                                Image.network(
                                  settings.qrCodeUrl!,
                                  width: double.infinity,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) {
                                    return const SizedBox(
                                      height: 280,
                                      child: Center(
                                        child: Icon(
                                          Icons.qr_code_2,
                                          size: 100,
                                          color: AppColors.secondaryText,
                                        ),
                                      ),
                                    );
                                  },
                                  loadingBuilder: (
                                    context,
                                    child,
                                    progress,
                                  ) {
                                    if (progress == null) return child;

                                    return const SizedBox(
                                      height: 280,
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    );
                                  },
                                )
                              else
                                const SizedBox(
                                  height: 280,
                                  child: Center(
                                    child: Text(
                                      'QR-код недоступен',
                                      style: TextStyle(
                                        color: AppColors.secondaryText,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.divider,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Сумма предоплаты',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${_formatPrice(_prepaymentAmount)} сом',
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${_formatPrice(settings.prepaymentPercent)}% '
                            'от ${_formatPrice(widget.totalAmount)} сом',
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.success,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'После оплаты нажмите «Я оплатил». '
                            'Заявка будет отправлена администратору '
                            'для проверки поступления средств.',
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(
                    color: AppColors.divider,
                  ),
                ),
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppColors.divider,
                        disabledForegroundColor: AppColors.secondaryText,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                      ),
                      onPressed: _isSubmitting || _orderCreated
                          ? null
                          : _confirmPayment,
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Я оплатил',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.navy,
                        side: const BorderSide(
                          color: AppColors.divider,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                      ),
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text(
                        'Завершить',
                        style: TextStyle(fontSize: 14),
                      ),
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
}