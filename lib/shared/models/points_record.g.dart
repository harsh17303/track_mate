// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'points_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PointsRecordAdapter extends TypeAdapter<PointsRecord> {
  @override
  final int typeId = 6;

  @override
  PointsRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PointsRecord(
      id: fields[0] as String,
      taskId: fields[1] as String,
      points: fields[2] as int,
      recordedAt: fields[3] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, PointsRecord obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.taskId)
      ..writeByte(2)
      ..write(obj.points)
      ..writeByte(3)
      ..write(obj.recordedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PointsRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
