enum ItemStatus { pending, bought, skipped }

class ListItem {
  const ListItem({
    required this.id,
    required this.listId,
    required this.name,
    required this.status,
    this.description = '',
    this.quantity = '1',
    this.price,
    this.boughtAt,
  });

  final String id;
  final String listId;
  final String name;
  final String description;
  final String quantity;
  final double? price;
  final ItemStatus status;
  final DateTime? boughtAt;

  ListItem copyWith({
    String? name,
    String? description,
    String? quantity,
    double? price,
    ItemStatus? status,
    DateTime? boughtAt,
    bool clearBoughtAt = false,
  }) {
    return ListItem(
      id: id,
      listId: listId,
      name: name ?? this.name,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      status: status ?? this.status,
      boughtAt: clearBoughtAt ? null : boughtAt ?? this.boughtAt,
    );
  }
}
