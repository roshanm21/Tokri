enum ItemStatus { pending, bought, skipped }

class ListItem {
  const ListItem({
    required this.id,
    required this.listId,
    required this.name,
    required this.status,
    this.description = '',
    this.quantity = 1,
    this.unit = 'count',
    this.expectedPrice,
    this.previousPrice,
    this.price,
    this.boughtAt,
  });

  final String id;
  final String listId;
  final String name;
  final String description;
  final double quantity;
  final String unit;
  final double? expectedPrice;
  final double? previousPrice;
  final double? price;
  final ItemStatus status;
  final DateTime? boughtAt;

  ListItem copyWith({
    String? name,
    String? description,
    double? quantity,
    String? unit,
    double? expectedPrice,
    double? previousPrice,
    double? price,
    ItemStatus? status,
    DateTime? boughtAt,
    bool clearBoughtAt = false,
    bool clearExpectedPrice = false,
    bool clearPreviousPrice = false,
  }) {
    return ListItem(
      id: id,
      listId: listId,
      name: name ?? this.name,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      expectedPrice:
          clearExpectedPrice ? null : expectedPrice ?? this.expectedPrice,
      previousPrice:
          clearPreviousPrice ? null : previousPrice ?? this.previousPrice,
      price: price ?? this.price,
      status: status ?? this.status,
      boughtAt: clearBoughtAt ? null : boughtAt ?? this.boughtAt,
    );
  }
}
