import 'package:hive_ce_flutter/hive_flutter.dart';

@HiveType(typeId: 2)
class Product {
  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageEmoji,
    required this.subtitle,
    required this.imageUrls,
  });

  @HiveField(0)
  String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  String category;
  @HiveField(3)
  double price;
  @HiveField(4)
  String imageEmoji;
  @HiveField(5)
  String subtitle;
  @HiveField(6)
  List<String> imageUrls;
}

class ProductAdapter extends TypeAdapter<Product> {
  @override
  final int typeId = 2;

  @override
  Product read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (int i = 0, n = reader.readByte(); i < n; i++)
        reader.readByte(): reader.read(),
    };
    return Product(
      id: fields[0] as String,
      name: fields[1] as String,
      category: fields[2] as String,
      price: fields[3] as double,
      imageEmoji: fields[4] as String,
      subtitle: fields[5] as String,
      imageUrls: (fields[6] as List?)?.cast<String>() ?? const [],
    );
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.price)
      ..writeByte(4)
      ..write(obj.imageEmoji)
      ..writeByte(5)
      ..write(obj.subtitle)
      ..writeByte(6)
      ..write(obj.imageUrls);
  }
}
