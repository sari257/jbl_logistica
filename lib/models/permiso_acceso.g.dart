// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'permiso_acceso.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PermisoAccesoAdapter extends TypeAdapter<PermisoAcceso> {
  @override
  final int typeId = 2;

  @override
  PermisoAcceso read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PermisoAcceso(
      id: fields[0] as String,
      equiposIds: (fields[1] as List).cast<String>(),
      supervisorId: fields[2] as String,
      fechaSubida: fields[3] as DateTime,
      destino: fields[4] as String,
      solicitante: fields[5] as String,
      ficha: fields[6] as String,
      pdfPath: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PermisoAcceso obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.equiposIds)
      ..writeByte(2)
      ..write(obj.supervisorId)
      ..writeByte(3)
      ..write(obj.fechaSubida)
      ..writeByte(4)
      ..write(obj.destino)
      ..writeByte(5)
      ..write(obj.solicitante)
      ..writeByte(6)
      ..write(obj.ficha)
      ..writeByte(7)
      ..write(obj.pdfPath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PermisoAccesoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
