// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'link_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LinkModelAdapter extends TypeAdapter<LinkModel> {
  @override
  final int typeId = 5;

  @override
  LinkModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LinkModel(
      id: fields[0] as String,
      sourceId: fields[1] as String,
      targetId: fields[2] as String,
      type: fields[3] as LinkType,
      isEnabled: fields[4] as bool,
      createdAt: fields[5] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, LinkModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.sourceId)
      ..writeByte(2)
      ..write(obj.targetId)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.isEnabled)
      ..writeByte(5)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LinkModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LinkTypeAdapter extends TypeAdapter<LinkType> {
  @override
  final int typeId = 4;

  @override
  LinkType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return LinkType.taskToTask;
      case 1:
        return LinkType.cardToCard;
      default:
        return LinkType.taskToTask;
    }
  }

  @override
  void write(BinaryWriter writer, LinkType obj) {
    switch (obj) {
      case LinkType.taskToTask:
        writer.writeByte(0);
        break;
      case LinkType.cardToCard:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LinkTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
