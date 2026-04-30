import 'package:hive_ce_flutter/hive_flutter.dart';

@HiveType(typeId: 1)
class Account {
  Account({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });

  @HiveField(0)
  String name;
  @HiveField(1)
  String email;
  @HiveField(2)
  String phone;
  @HiveField(3)
  String password;
}

class AccountAdapter extends TypeAdapter<Account> {
  @override
  final int typeId = 1;

  @override
  Account read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (int i = 0, n = reader.readByte(); i < n; i++)
        reader.readByte(): reader.read(),
    };
    return Account(
      name: fields[0] as String,
      email: fields[1] as String,
      phone: fields[2] as String,
      password: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Account obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.email)
      ..writeByte(2)
      ..write(obj.phone)
      ..writeByte(3)
      ..write(obj.password);
  }
}
