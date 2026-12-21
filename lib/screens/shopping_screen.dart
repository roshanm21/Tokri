import 'package:flutter/material.dart';

import '../data/list_repository.dart';
import '../data/models/list_item.dart';
import '../utils/formatters.dart';
import '../utils/quantity.dart';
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
    final purchase = await showDialog<_PurchaseDetails>(
      context: context,
      builder: (dialogContext) => _PurchaseDialog(item: item),
    );
    if (purchase == null || !context.mounted) return;
    await repository.markItemBought(
      item.id,
      purchase.finalPrice,
      expectedPrice: purchase.expectedPrice,
      clearExpectedPrice: purchase.expectedPrice == null,
      quantity: purchase.quantity,
      unit: purchase.unit,
    );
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
                      const _AllDoneBanner(),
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
                                        Text(
                                          'Qty: ${formatQuantity(item.quantity, item.unit)}',
                                        ),
                                        if (item.description.isNotEmpty)
                                          Text(item.description),
                                        if (item.expectedPrice != null)
                                          Text(
                                            'Expected/piece: ${formatRupees(item.expectedPrice!)}',
                                          ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    key: Key('mark-bought-${item.id}'),
                                    tooltip: 'Mark as brought',
                                    onPressed: () => _enterPrice(context, item),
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
      'Qty: ${formatQuantity(item.quantity, item.unit)}',
      if (item.description.isNotEmpty) item.description,
      if (item.expectedPrice != null)
        'Expected/piece: ${formatRupees(item.expectedPrice!)}',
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

class _PurchaseDetails {
  const _PurchaseDetails({
    required this.quantity,
    required this.unit,
    required this.finalPrice,
    this.expectedPrice,
  });

  final double quantity;
  final String unit;
  final double? expectedPrice;
  final double finalPrice;
}

class _PurchaseDialog extends StatefulWidget {
  const _PurchaseDialog({required this.item});

  final ListItem item;

  @override
  State<_PurchaseDialog> createState() => _PurchaseDialogState();
}

class _PurchaseDialogState extends State<_PurchaseDialog> {
  late final TextEditingController _quantityController = TextEditingController(
      text: formatQuantity(widget.item.quantity, 'count'));
  late final TextEditingController _expectedPriceController =
      TextEditingController(
    text: widget.item.expectedPrice?.toString() ?? '',
  );
  late final TextEditingController _finalPriceController =
  TextEditingController(
    text: widget.item.expectedPrice == null
        ? ''
        : (widget.item.expectedPrice! * widget.item.quantity).toString(),
  );
  late String _unit = widget.item.unit;
  bool _finalPriceEdited = false;
  String? _quantityError;
  String? _expectedPriceError;
  String? _finalPriceError;

  @override
  void dispose() {
    _quantityController.dispose();
    _expectedPriceController.dispose();
    _finalPriceController.dispose();
    super.dispose();
  }

  void _save() {
    final quantity = double.tryParse(_quantityController.text.trim());
    final expectedText = _expectedPriceController.text.trim();
    final expectedPrice =
        expectedText.isEmpty ? null : double.tryParse(expectedText);
    final finalPrice = double.tryParse(_finalPriceController.text.trim());

    final quantityError =
        quantity == null || !quantity.isFinite || quantity <= 0
            ? 'Enter a quantity greater than zero'
            : null;
    final expectedPriceError = expectedText.isNotEmpty &&
            (expectedPrice == null ||
                !expectedPrice.isFinite ||
                expectedPrice < 0)
        ? 'Enter a valid expected price'
        : null;
    final finalPriceError =
        finalPrice == null || !finalPrice.isFinite || finalPrice < 0
            ? 'Enter the final price'
            : null;
    if (quantityError != null ||
        expectedPriceError != null ||
        finalPriceError != null) {
      setState(() {
        _quantityError = quantityError;
        _expectedPriceError = expectedPriceError;
        _finalPriceError = finalPriceError;
      });
      return;
    }
    Navigator.of(context).pop(
      _PurchaseDetails(
        quantity: quantity!,
        unit: _unit,
        expectedPrice: expectedPrice,
        finalPrice: finalPrice!,
      ),
    );
  }

  void _updateCalculatedFinalPrice() {
    if (_finalPriceEdited) return;
    final quantity = double.tryParse(_quantityController.text.trim());
    final expectedPrice =
        double.tryParse(_expectedPriceController.text.trim());
    if (quantity == null ||
        !quantity.isFinite ||
        quantity <= 0 ||
        expectedPrice == null ||
        !expectedPrice.isFinite ||
        expectedPrice < 0) {
      _finalPriceController.clear();
      return;
    }
    _finalPriceController.text = (quantity * expectedPrice).toString();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text('Bought ${widget.item.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  key: const Key('shopping-quantity-input'),
                  controller: _quantityController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Quantity',
                    errorText: _quantityError,
                  ),
                  onChanged: (_) {
                    if (_quantityError != null) {
                      setState(() => _quantityError = null);
                    }
                    _updateCalculatedFinalPrice();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: const Key('shopping-unit-dropdown'),
                  value: _unit,
                  decoration: const InputDecoration(labelText: 'Unit'),
                  items: const [
                    DropdownMenuItem(value: 'count', child: Text('Count')),
                    DropdownMenuItem(value: 'kg', child: Text('kg')),
                    DropdownMenuItem(value: 'g', child: Text('g')),
                    DropdownMenuItem(value: 'L', child: Text('L')),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _unit = value);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('shopping-expected-price-input'),
            controller: _expectedPriceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Expected price per piece',
              prefixText: '₹ ',
              errorText: _expectedPriceError,
            ),
            onChanged: (_) {
              if (_expectedPriceError != null) {
                setState(() => _expectedPriceError = null);
              }
              _updateCalculatedFinalPrice();
            },
          ),
          if (double.tryParse(_quantityController.text.trim()) != null &&
              double.tryParse(_expectedPriceController.text.trim()) != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Expected total: ${formatRupees(
                    double.parse(_quantityController.text.trim()) *
                        double.parse(_expectedPriceController.text.trim()),
                  )}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('shopping-final-price-input'),
            controller: _finalPriceController,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Final total price',
              prefixText: '₹ ',
              errorText: _finalPriceError,
            ),
            onChanged: (_) {
              _finalPriceEdited = true;
              if (_finalPriceError != null) {
                setState(() => _finalPriceError = null);
              }
            },
            onSubmitted: (_) => _save(),
          ),
        ],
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
