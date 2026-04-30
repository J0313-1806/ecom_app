import 'package:hive_ce_flutter/hive_flutter.dart';

@HiveType(typeId: 5)
class SavedCard {
  SavedCard({
    required this.id,
    required this.holderName,
    required this.lastFour,
    required this.expiry,
  });

  @HiveField(0)
  String id;
  @HiveField(1)
  String holderName;
  @HiveField(2)
  String lastFour;
  @HiveField(3)
  String expiry;
}

class SavedCardAdapter extends TypeAdapter<SavedCard> {
  @override
  final int typeId = 5;

  @override
  SavedCard read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (int i = 0, n = reader.readByte(); i < n; i++)
        reader.readByte(): reader.read(),
    };
    return SavedCard(
      id: fields[0] as String,
      holderName: fields[1] as String,
      lastFour: fields[2] as String,
      expiry: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SavedCard obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.holderName)
      ..writeByte(2)
      ..write(obj.lastFour)
      ..writeByte(3)
      ..write(obj.expiry);
  }
}
