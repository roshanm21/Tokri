import 'package:flutter/material.dart';

import 'data/list_repository.dart';
import 'utils/formatters.dart';
import 'utils/quantity.dart';
import 'widgets/dashed_border.dart';

class CreateListScreen extends StatefulWidget {
  const CreateListScreen({
    super.key,
    required this.repository,
    required this.onCreated,
  });

  final ListRepository repository;
  final VoidCallback onCreated;

  @override
  State<CreateListScreen> createState() => _CreateListScreenState();
}

class _CreateListScreenState extends State<CreateListScreen> {
  final TextEditingController _listNameController = TextEditingController();
  final List<NewListItem> _items = [];
  bool _isSaving = false;

  bool get _hasUnsavedChanges =>
      _listNameController.text.trim().isNotEmpty || _items.isNotEmpty;

  @override
  void dispose() {
    _listNameController.dispose();
    super.dispose();
  }

  Future<void> _requestHome() async {
    if (_hasUnsavedChanges) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Discard this list?'),
          content: const Text('Your unsaved list will be lost.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Discard'),
            ),
          ],
        ),
      );
      if (discard != true || !mounted) return;
    }

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _openAddItemSheet() async {
    final item = await showModalBottomSheet<NewListItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (sheetContext) => AnimatedPadding(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeInOutCubic,
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: _AddItemSheet(repository: widget.repository),
      ),
    );
    if (item != null && mounted) {
      setState(() => _items.add(item));
    }
  }

  Future<void> _saveList() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await widget.repository.createList(
        name: _listNameController.text,
        items: _items,
      );
      if (mounted) widget.onCreated();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not create list: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSave =
        _listNameController.text.trim().isNotEmpty && _items.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create List'),
        leading: IconButton(
          key: const Key('home-button'),
          tooltip: 'Home',
          icon: const Icon(Icons.home_outlined),
          onPressed: _requestHome,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    key: const Key('create-list-name'),
                    controller: _listNameController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'List name',
                      hintText: 'e.g. Grocery',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Items',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  for (final (index, item) in _items.indexed)
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        title: Text(item.name),
                        subtitle: Text(
                          [
                            'Qty: ${formatQuantity(item.quantity, item.unit)}',
                            if (item.description.isNotEmpty) item.description,
                            if (item.expectedPrice != null)
                              'Expected/piece: ${formatRupees(item.expectedPrice!)}',
                          ].join(' · '),
                        ),
                        trailing: IconButton(
                          tooltip: 'Remove ${item.name}',
                          icon: const Icon(Icons.close),
                          onPressed: () =>
                              setState(() => _items.removeAt(index)),
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  DashedBorder(
                    color: Theme.of(context).colorScheme.outline,
                    child: InkWell(
                      key: const Key('write-list-button'),
                      borderRadius: BorderRadius.circular(16),
                      onTap: _openAddItemSheet,
                      child: SizedBox(
                        height: 72,
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Write a list',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('save-list-button'),
                  onPressed: canSave && !_isSaving ? _saveList : null,
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Create list'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddItemSheet extends StatefulWidget {
  const _AddItemSheet({required this.repository});

  final ListRepository repository;

  @override
  State<_AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<_AddItemSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _quantityController =
      TextEditingController(text: '1');
  final TextEditingController _expectedPriceController =
      TextEditingController();
  String _unit = 'count';
  String? _nameError;
  String? _quantityError;
  String? _priceError;
  double? _previousPrice;
  String? _selectedSuggestionName;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _expectedPriceController.dispose();
    super.dispose();
  }

  BroughtItemSuggestion? get _suggestion {
    final suggestions = widget.repository.suggestionsForName(
      _nameController.text,
    );
    return suggestions.isEmpty ? null : suggestions.first;
  }

  void _applySuggestion(BroughtItemSuggestion suggestion) {
    setState(() {
      _nameController.text = suggestion.name;
      _quantityController.text = formatQuantity(
        suggestion.quantity,
        'count',
      );
      _unit = normalizeQuantityUnit(suggestion.unit);
      _expectedPriceController.text = suggestion.previousPrice.toString();
      _previousPrice = suggestion.previousPrice;
      _selectedSuggestionName = suggestion.name;
    });
  }

  void _addItem() {
    final name = _nameController.text.trim();
    final quantity = double.tryParse(_quantityController.text.trim());
    final expectedPriceText = _expectedPriceController.text.trim();
    final expectedPrice =
        expectedPriceText.isEmpty ? null : double.tryParse(expectedPriceText);
    if (name.isEmpty) {
      setState(() => _nameError = 'Enter an item name');
      return;
    }
    if (quantity == null || !quantity.isFinite || quantity <= 0) {
      setState(() => _quantityError = 'Enter a quantity greater than zero');
      return;
    }
    if (expectedPriceText.isNotEmpty &&
        (expectedPrice == null ||
            !expectedPrice.isFinite ||
            expectedPrice < 0)) {
      setState(() => _priceError = 'Enter a valid expected price');
      return;
    }
    Navigator.of(context).pop(
      NewListItem(
        name: name,
        description: _descriptionController.text,
        quantity: quantity,
        unit: _unit,
        expectedPrice: expectedPrice,
        previousPrice: _previousPrice,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final suggestion = _suggestion;
    final colorScheme = Theme.of(context).colorScheme;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.42,
      maxChildSize: 0.94,
      snap: true,
      snapSizes: const [0.72, 0.94],
      builder: (context, scrollController) {
        return Material(
          color: Theme.of(context).colorScheme.surface,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  children: [
                    Text(
                      'Add an item to list',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      key: const Key('new-item-name'),
                      controller: _nameController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: 'Item name',
                        errorText: _nameError,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        final suggestionChanged = _selectedSuggestionName !=
                                null &&
                            value.trim() != _selectedSuggestionName;
                        if (_nameError != null || suggestionChanged) {
                          setState(() {
                            _nameError = null;
                            if (suggestionChanged) {
                              _previousPrice = null;
                              _selectedSuggestionName = null;
                            }
                          });
                        }
                      },
                    ),
                    if (suggestion != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          key: const Key('previous-item-suggestion'),
                          onPressed: () => _applySuggestion(suggestion),
                          style: TextButton.styleFrom(
                            foregroundColor:
                                colorScheme.onSurfaceVariant.withOpacity(0.68),
                          ),
                          child: Text(
                            '${suggestion.name} · previous ${formatRupees(suggestion.previousPrice)}',
                          ),
                        ),
                      ),
                    const SizedBox(height: 14),
                    TextField(
                      key: const Key('new-item-description'),
                      controller: _descriptionController,
                      minLines: 2,
                      maxLines: 2,
                      textAlignVertical: TextAlignVertical.top,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Add a note',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('new-item-quantity'),
                            controller: _quantityController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Quantity',
                              errorText: _quantityError,
                              border: const OutlineInputBorder(),
                            ),
                            onChanged: (_) {
                              if (_quantityError != null) {
                                setState(() => _quantityError = null);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            key: const Key('new-item-unit'),
                            value: _unit,
                            decoration: const InputDecoration(
                              labelText: 'Unit',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'count',
                                child: Text('Count'),
                              ),
                              DropdownMenuItem(
                                value: 'kg',
                                child: Text('kg'),
                              ),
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
                    const SizedBox(height: 14),
                    TextField(
                      key: const Key('new-item-expected-price'),
                      controller: _expectedPriceController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Expected price per piece',
                        prefixText: '₹ ',
                        errorText: _priceError,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (_) {
                        if (_priceError != null) {
                          setState(() => _priceError = null);
                        }
                      },
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('add-item-button'),
                      onPressed: _addItem,
                      icon: const Icon(Icons.add),
                      label: const Text('Add item'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
