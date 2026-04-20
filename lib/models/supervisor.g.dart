// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supervisor.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SupervisorAdapter extends TypeAdapter<Supervisor> {
  @override
  final int typeId = 1;

  @override
  Supervisor read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Supervisor(
      id: fields[0] as String,
      nombre: fields[1] as String,
      cargo: fields[2] as String,
      fotoCredencialPath: fields[3] as String,
      ine: fields[4] as String? ?? '',
      permiso: fields[5] as String? ?? '',
      ineBytes: fields[6] as Uint8List?,
      permisoBytes: fields[7] as Uint8List?,
    );
  }

  @override
  void write(BinaryWriter writer, Supervisor obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nombre)
      ..writeByte(2)
      ..write(obj.cargo)
      ..writeByte(3)
      ..write(obj.fotoCredencialPath)
      ..writeByte(4)
      ..write(obj.ine)
      ..writeByte(5)
      ..write(obj.permiso)
      ..writeByte(6)
      ..write(obj.ineBytes)
      ..writeByte(7)
      ..write(obj.permisoBytes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SupervisorAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
