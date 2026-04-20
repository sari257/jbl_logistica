import 'dart:typed_data';
import 'package:hive/hive.dart';

part 'equipo.g.dart';

@HiveType(typeId: 0)
class Equipo extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String marca;

  @HiveField(2)
  final String modelo;

  @HiveField(3)
  final String serie;

  @HiveField(4)
  final String fotoPath;

  @HiveField(5)
  final Uint8List? fotoBytes;

  Equipo({
    required this.id,
    required this.marca,
    required this.modelo,
    required this.serie,
    required this.fotoPath,
    this.fotoBytes,
  });

  Equipo copyWith({
    String? id,
    String? marca,
    String? modelo,
    String? serie,
    String? fotoPath,
    Uint8List? fotoBytes,
  }) {
    return Equipo(
      id: id ?? this.id,
      marca: marca ?? this.marca,
      modelo: modelo ?? this.modelo,
      serie: serie ?? this.serie,
      fotoPath: fotoPath ?? this.fotoPath,
      fotoBytes: fotoBytes ?? this.fotoBytes,
    );
  }
}