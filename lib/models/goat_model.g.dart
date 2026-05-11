// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goat_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GoatModelAdapter extends TypeAdapter<GoatModel> {
  @override
  final int typeId = 0;

  @override
  GoatModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GoatModel(
      id: fields[0] as String,
      tag: fields[1] as String,
      name: fields[2] as String,
      gender: fields[3] as String,
      weight: fields[4] as double,
      birthDate: fields[5] as DateTime,
      matingDate: fields[6] as DateTime?,
      lastDeworming: fields[7] as DateTime?,
      createdAt: fields[8] as DateTime?,
      updatedAt: fields[9] as DateTime?,
      weightHistory: (fields[10] as List?)
          ?.map((dynamic e) => (e as Map).cast<String, dynamic>())
          ?.toList(),
      photoPath: fields[11] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, GoatModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.tag)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.gender)
      ..writeByte(4)
      ..write(obj.weight)
      ..writeByte(5)
      ..write(obj.birthDate)
      ..writeByte(6)
      ..write(obj.matingDate)
      ..writeByte(7)
      ..write(obj.lastDeworming)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.updatedAt)
      ..writeByte(10)
      ..write(obj.weightHistory)
      ..writeByte(11)
      ..write(obj.photoPath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GoatModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
