import 'package:flutter/material.dart';

class SellerCard extends StatelessWidget {
  final String sellerName;
  final String? deliveryDay;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final bool isFavoriteProcessing;

  const SellerCard({
    super.key,
    required this.sellerName,
    required this.onTap,
    this.deliveryDay,
    this.isFavorite = false,
    this.onFavoriteTap,
    this.isFavoriteProcessing = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.store_outlined,
                          size: 26,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            sellerName,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    if (deliveryDay != null &&
                        deliveryDay!.trim().isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        'Доставка: ${deliveryDay!.trim()}',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (onFavoriteTap != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                tooltip: isFavorite
                    ? 'Убрать из избранного'
                    : 'Добавить в избранное',
                onPressed: isFavoriteProcessing
                    ? null
                    : onFavoriteTap,
                icon: isFavoriteProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        isFavorite
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: isFavorite
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
              ),
            ),
        ],
      ),
    );
  }
}