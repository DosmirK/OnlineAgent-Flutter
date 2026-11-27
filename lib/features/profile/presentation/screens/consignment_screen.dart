import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/dependencies.dart';
import '../../domain/entities/buyer_consignment.dart';

class ConsignmentScreen extends ConsumerWidget {
  const ConsignmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(profileViewModelProvider);
    final consignments = viewModel.consignments;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Консигнация'),
      ),
      body: RefreshIndicator(
        onRefresh: viewModel.loadConsignments,
        child: _buildBody(
          context,
          viewModel,
          consignments,
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    dynamic viewModel,
    List<BuyerConsignment> consignments,
  ) {
    if (viewModel.isLoadingConsignments &&
        consignments.isEmpty) {
      return ListView(
        physics: AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 300,
            child: Center(
              child: CircularProgressIndicator(),
            ),
          ),
        ],
      );
    }

    if (viewModel.consignmentError != null &&
        consignments.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 300,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      viewModel.consignmentError!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: viewModel.loadConsignments,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Повторить'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (consignments.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 300,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.credit_card_outlined,
                      size: 56,
                      color: Theme.of(context)
                          .colorScheme
                          .secondary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Консигнация не подключена',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'У вас пока нет доступных лимитов '
                      'от поставщиков.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Ваши лимиты и задолженности',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        ...consignments.map(
          (item) => _buildConsignmentCard(context, item),
        ),
      ],
    );
  }

  Widget _buildConsignmentCard(
    BuildContext context,
    BuyerConsignment item,
  ) {
    final theme = Theme.of(context);

    final limit = item.creditLimit;
    final debt = item.currentDebt;

    final isOverLimit = debt > limit;
    final isLimitReached = debt >= limit && limit > 0;
    final hasAvailableCredit = debt < limit;

    final progress = limit > 0
        ? (debt / limit).clamp(0.0, 1.0).toDouble()
        : 0.0;

    final statusText = isOverLimit
        ? 'Превышен лимит'
        : isLimitReached
            ? 'Лимит исчерпан'
            : hasAvailableCredit
                ? 'Доступно'
                : 'Лимит не установлен';

    final statusColor = isOverLimit
        ? Colors.orange
        : hasAvailableCredit
            ? Colors.green
            : theme.colorScheme.secondary;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor:
                      theme.colorScheme.primaryContainer,
                  child: Icon(
                    Icons.store_outlined,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.sellerName,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            Text(
              'Текущая задолженность',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${_formatMoney(debt)} сом',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Использовано лимита'),
                Text(
                  '${_formatMoney(debt)} / '
                  '${_formatMoney(limit)} сом',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 9,
                backgroundColor:
                    theme.colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  statusColor,
                ),
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Icon(
                  isOverLimit
                      ? Icons.warning_amber_rounded
                      : hasAvailableCredit
                          ? Icons.check_circle_outline
                          : Icons.lock_outline,
                  size: 18,
                  color: statusColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  '${_formatMoney(item.availableCredit)} сом',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatMoney(double value) {
    final amount = value % 1 == 0
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);

    return amount.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ' ',
    );
  }
}