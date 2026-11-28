// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProjectAdapter extends TypeAdapter<Project> {
  @override
  final int typeId = 0;

  @override
  Project read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Project(
      customerName: fields[0] as String,
      phoneNumber: fields[1] as String,
      location: fields[4] as String,
      createdAt: fields[2] as DateTime,
      materialAreas: (fields[5] as HiveList?)?.castHiveList(),
      workAreas: (fields[6] as HiveList?)?.castHiveList(),
      advanceAmount: fields[3] as double,
    );
  }

  @override
  void write(BinaryWriter writer, Project obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.customerName)
      ..writeByte(1)
      ..write(obj.phoneNumber)
      ..writeByte(2)
      ..write(obj.createdAt)
      ..writeByte(3)
      ..write(obj.advanceAmount)
      ..writeByte(4)
      ..write(obj.location)
      ..writeByte(5)
      ..write(obj.materialAreas)
      ..writeByte(6)
      ..write(obj.workAreas);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProjectAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
