import 'package:hive_ce_flutter/hive_flutter.dart';

import 'product.dart';

@HiveType(typeId: 3)
class OrderItem {
  OrderItem({
    required this.id,
    required this.product,
    required this.quantity,
    required this.status,
  });

  @HiveField(0)
  String id;
  @HiveField(1)
  Product product;
  @HiveField(2)
  int quantity;
  @HiveField(3)
  String status;
}

class OrderItemAdapter extends TypeAdapter<OrderItem> {
  @override
  final int typeId = 3;

  @override
  OrderItem read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (int i = 0, n = reader.readByte(); i < n; i++)
        reader.readByte(): reader.read(),
    };
    return OrderItem(
      id: fields[0] as String,
      product: fields[1] as Product,
      quantity: fields[2] as int,
      status: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, OrderItem obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.product)
      ..writeByte(2)
      ..write(obj.quantity)
      ..writeByte(3)
      ..write(obj.status);
  }
}
