// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'area_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AreaAdapter extends TypeAdapter<Area> {
  @override
  final int typeId = 2;

  @override
  Area read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Area(
      areaName: fields[0] as String,
      materials: (fields[1] as List?)?.cast<MaterialItem>(),
      works: (fields[3] as List?)?.cast<WorkItem>(),
      advanceAmount: fields[2] as double?,
      workDate: fields[4] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Area obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.areaName)
      ..writeByte(1)
      ..write(obj.materials)
      ..writeByte(2)
      ..write(obj.advanceAmount)
      ..writeByte(3)
      ..write(obj.works)
      ..writeByte(4)
      ..write(obj.workDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AreaAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
