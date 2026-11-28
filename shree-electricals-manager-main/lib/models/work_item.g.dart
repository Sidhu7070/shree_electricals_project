// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WorkItemAdapter extends TypeAdapter<WorkItem> {
  @override
  final int typeId = 6;

  @override
  WorkItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WorkItem(
      name: fields[0] as String,
      quantity: fields[1] as double,
      price: fields[2] as double,
      isSelected: fields[3] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, WorkItem obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.quantity)
      ..writeByte(2)
      ..write(obj.price)
      ..writeByte(3)
      ..write(obj.isSelected);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
