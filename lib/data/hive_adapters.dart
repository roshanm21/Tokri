import 'package:hive/hive.dart';

import 'models/list_item.dart';
import 'models/shopping_list.dart';

class ShoppingListAdapter extends TypeAdapter<ShoppingList> {
  @override
  int get typeId => 0;

  @override
  ShoppingList read(BinaryReader reader) {
    final fields = <int, dynamic>{};
    final fieldCount = reader.readByte();
    for (var index = 0; index < fieldCount; index++) {
      fields[reader.readByte()] = reader.read();
    }

    return ShoppingList(
      id: fields[0] as String,
      name: fields[1] as String,
      createdAt: fields[2] as DateTime,
      completedAt: fields[3] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, ShoppingList obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.createdAt)
      ..writeByte(3)
      ..write(obj.completedAt);
  }
}

class ListItemAdapter extends TypeAdapter<ListItem> {
  @override
  int get typeId => 1;

  @override
  ListItem read(BinaryReader reader) {
    final fields = <int, dynamic>{};
    final fieldCount = reader.readByte();
    for (var index = 0; index < fieldCount; index++) {
      fields[reader.readByte()] = reader.read();
    }

    final legacyQuantity = _parseLegacyQuantity(fields[4] as String?);
    final storedQuantity = fields[8];
    final storedExpectedPrice = fields[10];
    final storedPreviousPrice = fields[11];
    return ListItem(
      id: fields[0] as String,
      listId: fields[1] as String,
      name: fields[2] as String,
      description: fields[3] as String,
      quantity:
          storedQuantity is num ? storedQuantity.toDouble() : legacyQuantity.$1,
      unit: fields[9] as String? ?? legacyQuantity.$2,
      expectedPrice:
          storedExpectedPrice is num ? storedExpectedPrice.toDouble() : null,
      previousPrice:
          storedPreviousPrice is num ? storedPreviousPrice.toDouble() : null,
      price: fields[5] as double?,
      status: ItemStatus.values[fields[6] as int],
      boughtAt: fields[7] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, ListItem obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.listId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(_legacyQuantity(obj.quantity, obj.unit))
      ..writeByte(5)
      ..write(obj.price)
      ..writeByte(6)
      ..write(obj.status.index)
      ..writeByte(7)
      ..write(obj.boughtAt)
      ..writeByte(8)
      ..write(obj.quantity)
      ..writeByte(9)
      ..write(obj.unit)
      ..writeByte(10)
      ..write(obj.expectedPrice)
      ..writeByte(11)
      ..write(obj.previousPrice);
  }

  (double, String) _parseLegacyQuantity(String? value) {
    final match = RegExp(r'^(\d+(?:[.,]\d+)?)\s*([a-zA-Z]*)$')
        .firstMatch(value?.trim() ?? '');
    if (match == null) return (1, 'count');

    final magnitude = double.tryParse(match.group(1)!.replaceAll(',', '.'));
    if (magnitude == null || !magnitude.isFinite || magnitude <= 0) {
      return (1, 'count');
    }

    final rawUnit = match.group(2)?.toLowerCase() ?? '';
    final unit = switch (rawUnit) {
      'kg' => 'kg',
      'g' => 'g',
      'l' => 'L',
      _ => rawUnit.isEmpty ? 'count' : rawUnit,
    };
    return (magnitude, unit);
  }

  String _legacyQuantity(double quantity, String unit) {
    final magnitude = quantity == quantity.roundToDouble()
        ? quantity.toInt().toString()
        : quantity.toString();
    return unit == 'count' ? magnitude : '$magnitude$unit';
  }
}
