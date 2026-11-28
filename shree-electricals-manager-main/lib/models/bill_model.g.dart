// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bill_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SavedBillAdapter extends TypeAdapter<SavedBill> {
  @override
  final int typeId = 4;

  @override
  SavedBill read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SavedBill(
      customerName: fields[0] as String,
      fileName: fields[1] as String,
      filePath: fields[2] as String,
      generatedAt: fields[3] as DateTime,
      totalAmount: fields[4] as double,
    );
  }

  @override
  void write(BinaryWriter writer, SavedBill obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.customerName)
      ..writeByte(1)
      ..write(obj.fileName)
      ..writeByte(2)
      ..write(obj.filePath)
      ..writeByte(3)
      ..write(obj.generatedAt)
      ..writeByte(4)
      ..write(obj.totalAmount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedBillAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
