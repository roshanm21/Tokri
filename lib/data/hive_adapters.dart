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

    return ListItem(
      id: fields[0] as String,
      listId: fields[1] as String,
      name: fields[2] as String,
      description: fields[3] as String,
      quantity: fields[4] as String,
      price: fields[5] as double?,
      status: ItemStatus.values[fields[6] as int],
      boughtAt: fields[7] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, ListItem obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.listId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.quantity)
      ..writeByte(5)
      ..write(obj.price)
      ..writeByte(6)
      ..write(obj.status.index)
      ..writeByte(7)
      ..write(obj.boughtAt);
  }
}
