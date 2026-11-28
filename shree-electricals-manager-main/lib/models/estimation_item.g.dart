// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'estimation_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EstimationItemAdapter extends TypeAdapter<EstimationItem> {
  @override
  final int typeId = 1;

  @override
  EstimationItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EstimationItem(
      itemName: fields[0] as String,
      quantity: fields[1] as double,
      rate: fields[2] as double,
    );
  }

  @override
  void write(BinaryWriter writer, EstimationItem obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.itemName)
      ..writeByte(1)
      ..write(obj.quantity)
      ..writeByte(2)
      ..write(obj.rate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EstimationItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
