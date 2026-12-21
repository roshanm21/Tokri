class ShoppingList {
  const ShoppingList({
    required this.id,
    required this.name,
    required this.createdAt,
    this.completedAt,
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime? completedAt;

  ShoppingList copyWith({
    String? name,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return ShoppingList(
      id: id,
      name: name ?? this.name,
      createdAt: createdAt,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
    );
  }
}
