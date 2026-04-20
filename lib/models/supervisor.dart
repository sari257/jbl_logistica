import 'dart:typed_data';
import 'package:hive/hive.dart';

part 'supervisor.g.dart';

@HiveType(typeId: 1)
class Supervisor extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String nombre;

  @HiveField(2)
  final String cargo;

  @HiveField(3)
  final String fotoCredencialPath;

  @HiveField(4)
  final String ine;

  @HiveField(5)
  final String permiso;

  @HiveField(6)
  final Uint8List? ineBytes;

  @HiveField(7)
  final Uint8List? permisoBytes;

  Supervisor({
    required this.id,
    required this.nombre,
    required this.cargo,
    required this.fotoCredencialPath,
    this.ine = '',
    this.permiso = '',
    this.ineBytes,
    this.permisoBytes,
  });

  Supervisor copyWith({
    String? id,
    String? nombre,
    String? cargo,
    String? fotoCredencialPath,
    String? ine,
    String? permiso,
    Uint8List? ineBytes,
    Uint8List? permisoBytes,
  }) {
    return Supervisor(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      cargo: cargo ?? this.cargo,
      fotoCredencialPath: fotoCredencialPath ?? this.fotoCredencialPath,
      ine: ine ?? this.ine,
      permiso: permiso ?? this.permiso,
      ineBytes: ineBytes ?? this.ineBytes,
      permisoBytes: permisoBytes ?? this.permisoBytes,
    );
  }
}