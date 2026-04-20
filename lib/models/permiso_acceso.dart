import 'package:hive/hive.dart';

part 'permiso_acceso.g.dart';

@HiveType(typeId: 2)
class PermisoAcceso extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final List<String> equiposIds;

  @HiveField(2)
  final String supervisorId;

  @HiveField(3)
  final DateTime fechaSubida;

  @HiveField(4)
  final String destino;

  @HiveField(5)
  final String solicitante;

  @HiveField(6)
  final String ficha;

  @HiveField(7)
  final String? pdfPath;

  PermisoAcceso({
    required this.id,
    required this.equiposIds,
    required this.supervisorId,
    required this.fechaSubida,
    required this.destino,
    required this.solicitante,
    required this.ficha,
    this.pdfPath,
  });

  PermisoAcceso copyWith({
    String? id,
    List<String>? equiposIds,
    String? supervisorId,
    DateTime? fechaSubida,
    String? destino,
    String? solicitante,
    String? ficha,
    String? pdfPath,
  }) {
    return PermisoAcceso(
      id: id ?? this.id,
      equiposIds: equiposIds ?? this.equiposIds,
      supervisorId: supervisorId ?? this.supervisorId,
      fechaSubida: fechaSubida ?? this.fechaSubida,
      destino: destino ?? this.destino,
      solicitante: solicitante ?? this.solicitante,
      ficha: ficha ?? this.ficha,
      pdfPath: pdfPath ?? this.pdfPath,
    );
  }
}