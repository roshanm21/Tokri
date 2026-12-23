import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/list_item.dart';
import 'models/shopping_list.dart';

class NewListItem {
  const NewListItem({
    required this.name,
    this.description = '',
    this.quantity = 1,
    this.unit = 'count',
    this.expectedPrice,
    this.previousPrice,
  });

  final String name;
  final String description;
  final double quantity;
  final String unit;
  final double? expectedPrice;
  final double? previousPrice;
}

class BroughtItemSuggestion {
  const BroughtItemSuggestion({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.previousPrice,
  });

  final String name;
  final double quantity;
  final String unit;
  final double previousPrice;
}

class ShoppingListSummary {
  const ShoppingListSummary({
    required this.list,
    required this.items,
  });

  final ShoppingList list;
  final List<ListItem> items;

  int get totalItems => items.length;

  int get pendingItems =>
      items.where((item) => item.status == ItemStatus.pending).length;

  int get completedItems => totalItems - pendingItems;

  bool get isCompleted => pendingItems == 0;

  double get progress => totalItems == 0 ? 1 : completedItems / totalItems;

  double get spentSoFar => items
      .where((item) => item.status == ItemStatus.bought)
      .fold(0, (total, item) => total + (item.price ?? 0));
}

class ListRepository extends ChangeNotifier {
  ListRepository({
    required Box<ShoppingList> listsBox,
    required Box<ListItem> itemsBox,
  })  : _listsBox = listsBox,
        _itemsBox = itemsBox {
    _listsListenable = _listsBox.listenable();
    _itemsListenable = _itemsBox.listenable();
    _listsListenable.addListener(_notifyChanged);
    _itemsListenable.addListener(_notifyChanged);
  }

  final Box<ShoppingList> _listsBox;
  final Box<ListItem> _itemsBox;
  final Random _random = Random();
  late final ValueListenable<Box<ShoppingList>> _listsListenable;
  late final ValueListenable<Box<ListItem>> _itemsListenable;

  void _notifyChanged() => notifyListeners();

  List<ShoppingList> get lists {
    final result = _listsBox.values.toList();
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  List<ListItem> get allItems => _itemsBox.values.toList();

  List<ListItem> get boughtItemsToday {
    final now = DateTime.now();
    return _itemsBox.values
        .where(
          (item) =>
              item.status == ItemStatus.bought &&
              item.boughtAt != null &&
              _isSameDay(item.boughtAt!.toLocal(), now),
        )
        .toList();
  }

  List<BroughtItemSuggestion> suggestionsForName(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.length < 3) return const [];

    final boughtItems = _itemsBox.values
        .where(
          (item) =>
              item.status == ItemStatus.bought &&
              item.price != null &&
              item.name.toLowerCase().startsWith(normalizedQuery) &&
              item.name.toLowerCase() != normalizedQuery,
        )
        .toList()
      ..sort(
        (a, b) =>
            (b.boughtAt ?? DateTime(0)).compareTo(a.boughtAt ?? DateTime(0)),
      );
    final seenNames = <String>{};
    return boughtItems
        .where((item) => seenNames.add(item.name.toLowerCase()))
        .map(
          (item) => BroughtItemSuggestion(
            name: item.name,
            quantity: item.quantity,
            unit: item.unit,
            previousPrice: item.price! / item.quantity,
          ),
        )
        .toList();
  }

double get expectedTotalThisMonth {
  return boughtItemsThisMonth.fold<double>(0, (total, item) {
    final actual = item.price ?? 0;
    final expected = item.expectedPrice == null
        ? actual
        : item.expectedPrice! * item.quantity;
    return total + expected;
  });
}

double get savedThisMonth {
  final diff = expectedTotalThisMonth - spentThisMonth;
  return diff > 0 ? diff : 0;
}
  double get netPnlThisMonth => expectedTotalThisMonth - spentThisMonth;
  
List<ListItem> get boughtItemsThisMonth {
    final now = DateTime.now();
    return _itemsBox.values
        .where(
          (item) =>
              item.status == ItemStatus.bought &&
              item.boughtAt != null &&
              _isSameMonth(item.boughtAt!.toLocal(), now),
        )
        .toList();
  }

  double get spentThisMonth {
    return boughtItemsThisMonth.fold<double>(
      0,
      (total, item) => total + (item.price ?? 0),
    );
  }
  List<ShoppingListSummary> get summaries {
    return lists
        .map(
          (list) => ShoppingListSummary(
            list: list,
            items: itemsForList(list.id),
          ),
        )
        .toList();
  }

  double get spentToday {
    final now = DateTime.now();
    return _itemsBox.values
        .where(
          (item) =>
              item.status == ItemStatus.bought &&
              item.boughtAt != null &&
              _isSameDay(item.boughtAt!.toLocal(), now),
        )
        .fold(0, (total, item) => total + (item.price ?? 0));
  }

  ShoppingList? listById(String id) => _listsBox.get(id);

  List<ListItem> itemsForList(String listId) {
    return _itemsBox.values.where((item) => item.listId == listId).toList();
  }

  ListItem? itemById(String id) => _itemsBox.get(id);

  Future<ShoppingList> createList({
    required String name,
    required List<NewListItem> items,
  }) async {
    final trimmedName = name.trim();
    final validItems =
        items.where((item) => item.name.trim().isNotEmpty).toList();
    if (trimmedName.isEmpty || validItems.isEmpty) {
      throw ArgumentError('A list name and at least one item are required.');
    }
    for (final item in validItems) {
      if (!item.quantity.isFinite || item.quantity <= 0) {
        throw ArgumentError.value(
          item.quantity,
          'quantity',
          'Item quantity must be greater than zero.',
        );
      }
      if (item.expectedPrice != null &&
          (!item.expectedPrice!.isFinite || item.expectedPrice! < 0)) {
        throw ArgumentError.value(
          item.expectedPrice,
          'expectedPrice',
          'Expected price must be non-negative.',
        );
      }
      if (item.previousPrice != null &&
          (!item.previousPrice!.isFinite || item.previousPrice! < 0)) {
        throw ArgumentError.value(
          item.previousPrice,
          'previousPrice',
          'Previous price must be non-negative.',
        );
      }
    }

    final now = DateTime.now();
    final listId = _newId();
    final shoppingList = ShoppingList(
      id: listId,
      name: trimmedName,
      createdAt: now,
    );
    final savedItems = <String, ListItem>{};

    for (final item in validItems) {
      final id = _newId();
      savedItems[id] = ListItem(
        id: id,
        listId: listId,
        name: item.name.trim(),
        description: item.description.trim(),
        quantity: item.quantity,
        unit: item.unit,
        expectedPrice: item.expectedPrice,
        previousPrice: item.previousPrice,
        status: ItemStatus.pending,
      );
    }

    await _itemsBox.putAll(savedItems);
    await _listsBox.put(listId, shoppingList);
    return shoppingList;
  }

  Future<void> renameList(String id, String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'List name cannot be empty.');
    }
    final list = _requireList(id);
    await _listsBox.put(id, list.copyWith(name: trimmedName));
  }

  Future<void> deleteList(String id) async {
    _requireList(id);
    final items = itemsForList(id);
    await _listsBox.delete(id);
    await _itemsBox.deleteAll(items.map((item) => item.id));
  }

  Future<void> markItemBought(
    String id,
    double price, {
    double? expectedPrice,
    double? quantity,
    String? unit,
    bool clearExpectedPrice = false,
  }) async {
    if (!price.isFinite || price < 0) {
      throw ArgumentError.value(price, 'price', 'Price must be non-negative.');
    }
    if (expectedPrice != null &&
        (!expectedPrice.isFinite || expectedPrice < 0)) {
      throw ArgumentError.value(
        expectedPrice,
        'expectedPrice',
        'Expected price must be non-negative.',
      );
    }
    if (quantity != null && (!quantity.isFinite || quantity <= 0)) {
      throw ArgumentError.value(
        quantity,
        'quantity',
        'Item quantity must be greater than zero.',
      );
    }
    final item = _requirePurchasableItem(id);
    await _itemsBox.put(
      id,
      item.copyWith(
        price: price,
        expectedPrice: expectedPrice,
        clearExpectedPrice: clearExpectedPrice,
        quantity: quantity,
        unit: unit,
        status: ItemStatus.bought,
        boughtAt: DateTime.now(),
      ),
    );
    await _updateListCompletion(item.listId);
  }

  Future<void> skipItem(String id) async {
    final item = _requirePendingItem(id);
    await _itemsBox.put(
      id,
      item.copyWith(
        status: ItemStatus.skipped,
        clearBoughtAt: true,
      ),
    );
    await _updateListCompletion(item.listId);
  }

  ShoppingList _requireList(String id) {
    final list = listById(id);
    if (list == null) {
      throw StateError('Shopping list "$id" was not found.');
    }
    return list;
  }

  ListItem _requirePendingItem(String id) {
    final item = itemById(id);
    if (item == null) {
      throw StateError('List item "$id" was not found.');
    }
    if (item.status != ItemStatus.pending) {
      throw StateError('List item "${item.name}" is no longer pending.');
    }
    return item;
  }

  ListItem _requirePurchasableItem(String id) {
    final item = itemById(id);
    if (item == null) {
      throw StateError('List item "$id" was not found.');
    }
    if (item.status == ItemStatus.bought) {
      throw StateError('List item "${item.name}" is already bought.');
    }
    return item;
  }

  Future<void> _updateListCompletion(String listId) async {
    final list = _requireList(listId);
    final hasPendingItems = itemsForList(listId).any(
      (item) => item.status == ItemStatus.pending,
    );
    final completedAt =
        hasPendingItems ? null : list.completedAt ?? DateTime.now();
    await _listsBox.put(
      listId,
      list.copyWith(
        completedAt: completedAt,
        clearCompletedAt: hasPendingItems,
      ),
    );
  }

  String _newId() {
    String id;
    do {
      id =
          '${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(1 << 32)}';
    } while (_listsBox.containsKey(id) || _itemsBox.containsKey(id));
    return id;
  }

  static bool _isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }
  static bool _isSameMonth(DateTime first, DateTime second) {
    return first.year == second.year && first.month == second.month;
  }

  @override
  void dispose() {
    _listsListenable.removeListener(_notifyChanged);
    _itemsListenable.removeListener(_notifyChanged);
    super.dispose();
  }
}

