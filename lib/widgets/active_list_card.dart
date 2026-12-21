import 'package:flutter/material.dart';

import '../data/list_repository.dart';
import '../utils/formatters.dart';

class ActiveListCard extends StatelessWidget {
  const ActiveListCard({
    super.key,
    required this.summary,
    required this.onTap,
    required this.onLongPress,
  });

  final ShoppingListSummary summary;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.shopping_basket_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      summary.list.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  TextButton.icon(
                    key: Key('start-shopping-${summary.list.id}'),
                    onPressed: onTap,
                    icon: const Icon(Icons.shopping_cart_outlined),
                    label: const Text('Start shopping'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${summary.pendingItems} of ${summary.totalItems} left',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '${formatRupees(summary.spentSoFar)} so far',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: summary.progress,
                minHeight: 7,
                borderRadius: BorderRadius.circular(8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
