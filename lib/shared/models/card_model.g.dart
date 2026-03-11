// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CardModelAdapter extends TypeAdapter<CardModel> {
  @override
  final int typeId = 1;

  @override
  CardModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CardModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      category: fields[3] as String,
      colorHex: fields[4] as String,
      icon: fields[5] as String,
      lifecycleType: fields[6] as LifecycleType,
      startDate: fields[7] as DateTime?,
      endDate: fields[8] as DateTime?,
      isActive: fields[9] as bool,
      createdAt: fields[10] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, CardModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.colorHex)
      ..writeByte(5)
      ..write(obj.icon)
      ..writeByte(6)
      ..write(obj.lifecycleType)
      ..writeByte(7)
      ..write(obj.startDate)
      ..writeByte(8)
      ..write(obj.endDate)
      ..writeByte(9)
      ..write(obj.isActive)
      ..writeByte(10)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CardModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LifecycleTypeAdapter extends TypeAdapter<LifecycleType> {
  @override
  final int typeId = 0;

  @override
  LifecycleType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return LifecycleType.daily;
      case 1:
        return LifecycleType.weekly;
      case 2:
        return LifecycleType.monthly;
      case 3:
        return LifecycleType.dateRange;
      case 4:
        return LifecycleType.oneTime;
      default:
        return LifecycleType.daily;
    }
  }

  @override
  void write(BinaryWriter writer, LifecycleType obj) {
    switch (obj) {
      case LifecycleType.daily:
        writer.writeByte(0);
        break;
      case LifecycleType.weekly:
        writer.writeByte(1);
        break;
      case LifecycleType.monthly:
        writer.writeByte(2);
        break;
      case LifecycleType.dateRange:
        writer.writeByte(3);
        break;
      case LifecycleType.oneTime:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LifecycleTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
