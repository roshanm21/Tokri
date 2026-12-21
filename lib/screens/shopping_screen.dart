import 'package:flutter/material.dart';

import '../data/list_repository.dart';
import '../data/models/list_item.dart';
import '../widgets/dashed_border.dart';

class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({
    super.key,
    required this.repository,
    required this.listId,
  });

  final ListRepository repository;
  final String listId;

  Future<void> _enterPrice(BuildContext context, ListItem item) async {
    final price = await showDialog<double>(
      context: context,
      builder: (dialogContext) => _PriceDialog(itemName: item.name),
    );
    if (price == null || !context.mounted) return;
    await repository.markItemBought(item.id, price);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: repository,
      builder: (context, _) {
        final list = repository.listById(listId);
        final items = repository.itemsForList(listId);
        final pendingItems =
            items.where((item) => item.status == ItemStatus.pending).toList();
        final skippedItems =
            items.where((item) => item.status == ItemStatus.skipped).toList();

        return Scaffold(
          appBar: AppBar(title: Text(list?.name ?? 'Shopping')),
          body: list == null
              ? const Center(child: Text('This list could not be found.'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      list.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    if (pendingItems.isEmpty) ...[
                      const SizedBox(height: 16),
                      _AllDoneBanner(),
                    ],
                    if (pendingItems.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      for (final item in pendingItems)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Dismissible(
                            key: ValueKey(item.id),
                            direction: DismissDirection.startToEnd,
                            background: Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade100,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              alignment: Alignment.centerLeft,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.remove_circle_outline,
                                    color: Colors.deepOrange.shade700,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Skipped',
                                    style: TextStyle(
                                      color: Colors.deepOrange.shade700,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            onDismissed: (_) async {
                              await repository.skipItem(item.id);
                            },
                            child: _PendingItemCard(
                              item: item,
                              onTap: () => _enterPrice(context, item),
                              onMarkBought: () => _enterPrice(context, item),
                            ),
                          ),
                        ),
                    ],
                    if (skippedItems.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Skipped',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      for (final item in skippedItems)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: DashedBorder(
                            key: Key('skipped-item-${item.id}'),
                            color: Colors.deepOrange,
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        if (item.quantity.isNotEmpty)
                                          Text('Qty: ${item.quantity}'),
                                        if (item.description.isNotEmpty)
                                          Text(item.description),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    key: Key('mark-bought-${item.id}'),
                                    tooltip: 'Mark as brought',
                                    onPressed: () =>
                                        _enterPrice(context, item),
                                    icon: const Icon(
                                      Icons.check_circle_outline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

class _PendingItemCard extends StatelessWidget {
  const _PendingItemCard({
    required this.item,
    required this.onTap,
    required this.onMarkBought,
  });

  final ListItem item;
  final VoidCallback onTap;
  final VoidCallback onMarkBought;

  @override
  Widget build(BuildContext context) {
    final details = [
      if (item.quantity.isNotEmpty) 'Qty: ${item.quantity}',
      if (item.description.isNotEmpty) item.description,
    ].join(' · ');

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        title: Text(item.name),
        subtitle: details.isEmpty ? null : Text(details),
        trailing: IconButton(
          key: Key('mark-bought-${item.id}'),
          tooltip: 'Mark as brought',
          onPressed: onMarkBought,
          icon: const Icon(Icons.check_circle_outline),
        ),
      ),
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  const _AllDoneBanner();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: const ListTile(
        leading: Icon(Icons.check_circle_outline),
        title: Text('All done!'),
        subtitle: Text('Every item was bought or skipped.'),
      ),
    );
  }
}

class _PriceDialog extends StatefulWidget {
  const _PriceDialog({required this.itemName});

  final String itemName;

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final price = double.tryParse(_controller.text.trim());
    if (price == null || !price.isFinite || price < 0) {
      setState(() => _errorText = 'Enter a valid non-negative price');
      return;
    }
    Navigator.of(context).pop(price);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Price for ${widget.itemName}'),
      content: TextField(
        key: const Key('shopping-price-input'),
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: 'Price',
          prefixText: '₹ ',
          errorText: _errorText,
        ),
        onChanged: (_) {
          if (_errorText != null) setState(() => _errorText = null);
        },
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save-price-button'),
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
