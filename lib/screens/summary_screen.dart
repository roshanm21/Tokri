import 'package:flutter/material.dart';

import '../data/list_repository.dart';
import '../data/models/list_item.dart';
import '../utils/formatters.dart';
import '../utils/quantity.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({
    super.key,
    required this.repository,
    required this.listId,
  });

  final ListRepository repository;
  final String listId;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: repository,
      builder: (context, _) {
        final list = repository.listById(listId);
        final items = repository.itemsForList(listId);
        final boughtItems =
            items.where((item) => item.status == ItemStatus.bought).toList();
        final skippedItems =
            items.where((item) => item.status == ItemStatus.skipped).toList();
        final spent = boughtItems.fold<double>(
          0,
          (total, item) => total + (item.price ?? 0),
        );

        return Scaffold(
          appBar: AppBar(title: Text(list?.name ?? 'Summary')),
          body: list == null
              ? const Center(child: Text('This list could not be found.'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total spent',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              formatRupees(spent),
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _SummarySection(
                      title: 'Bought items',
                      emptyMessage: 'No bought items',
                      items: boughtItems,
                      trailing: (item) => formatRupees(item.price ?? 0),
                    ),
                    const SizedBox(height: 16),
                    _SummarySection(
                      title: 'Skipped items',
                      emptyMessage: 'No skipped items',
                      items: skippedItems,
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _SummarySection extends StatelessWidget {
  const _SummarySection({
    required this.title,
    required this.emptyMessage,
    required this.items,
    this.trailing,
  });

  final String title;
  final String emptyMessage;
  final List<ListItem> items;
  final String Function(ListItem)? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              emptyMessage,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else
          for (final item in items)
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: Icon(
                  item.status == ItemStatus.bought
                      ? Icons.check_circle_outline
                      : Icons.remove_circle_outline,
                ),
                title: Text(item.name),
                subtitle: Text(
                  [
                    'Qty: ${formatQuantity(item.quantity, item.unit)}',
                    if (item.description.isNotEmpty) item.description,
                  ].join(' · '),
                ),
                trailing: trailing == null ? null : Text(trailing!(item)),
              ),
            ),
      ],
    );
  }
}
