import 'package:hive_ce_flutter/hive_flutter.dart';

@HiveType(typeId: 4)
class SavedAddress {
  SavedAddress({
    required this.id,
    required this.label,
    required this.line1,
    required this.city,
    required this.zip,
  });

  @HiveField(0)
  String id;
  @HiveField(1)
  String label;
  @HiveField(2)
  String line1;
  @HiveField(3)
  String city;
  @HiveField(4)
  String zip;
}

class SavedAddressAdapter extends TypeAdapter<SavedAddress> {
  @override
  final int typeId = 4;

  @override
  SavedAddress read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (int i = 0, n = reader.readByte(); i < n; i++)
        reader.readByte(): reader.read(),
    };
    return SavedAddress(
      id: fields[0] as String,
      label: fields[1] as String,
      line1: fields[2] as String,
      city: fields[3] as String,
      zip: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SavedAddress obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.label)
      ..writeByte(2)
      ..write(obj.line1)
      ..writeByte(3)
      ..write(obj.city)
      ..writeByte(4)
      ..write(obj.zip);
  }
}
