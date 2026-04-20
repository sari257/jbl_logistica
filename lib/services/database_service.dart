import 'package:hive_flutter/hive_flutter.dart';
import '../models/equipo.dart';
import '../models/supervisor.dart';
import '../models/permiso_acceso.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  bool _isInitialized = false;

  Future<void> initDatabase() async {
    if (_isInitialized) return;
    
    await Hive.initFlutter();
    
    // Registrar Adaptadores
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(EquipoAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(SupervisorAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(PermisoAccesoAdapter());

    // Abrir cajas (tablas)
    await Hive.openBox<Equipo>('equipos');
    await Hive.openBox<Supervisor>('supervisores');
    await Hive.openBox<PermisoAcceso>('permisos');
    
    _isInitialized = true;
  }

  // --- CRUD Equipo ---
  Future<void> insertEquipo(Equipo equipo) async {
    final box = Hive.box<Equipo>('equipos');
    await box.put(equipo.id, equipo);
  }

  Future<List<Equipo>> getEquipos() async {
    final box = Hive.box<Equipo>('equipos');
    return box.values.toList();
  }

  Future<Equipo?> getEquipoById(String id) async {
    final box = Hive.box<Equipo>('equipos');
    return box.get(id);
  }

  Future<void> updateEquipo(Equipo equipo) async {
    final box = Hive.box<Equipo>('equipos');
    await box.put(equipo.id, equipo);
  }

  Future<void> deleteEquipo(String id) async {
    final box = Hive.box<Equipo>('equipos');
    await box.delete(id);
  }

  // --- CRUD Supervisor ---
  Future<void> insertSupervisor(Supervisor supervisor) async {
    final box = Hive.box<Supervisor>('supervisores');
    await box.put(supervisor.id, supervisor);
  }

  Future<List<Supervisor>> getSupervisores() async {
    final box = Hive.box<Supervisor>('supervisores');
    return box.values.toList();
  }

  Future<Supervisor?> getSupervisorById(String id) async {
    final box = Hive.box<Supervisor>('supervisores');
    return box.get(id);
  }

  Future<void> updateSupervisor(Supervisor supervisor) async {
    final box = Hive.box<Supervisor>('supervisores');
    await box.put(supervisor.id, supervisor);
  }

  Future<void> deleteSupervisor(String id) async {
    final box = Hive.box<Supervisor>('supervisores');
    await box.delete(id);
  }

  // --- CRUD PermisoAcceso ---
  Future<void> insertPermisoAcceso(PermisoAcceso permiso) async {
    final box = Hive.box<PermisoAcceso>('permisos');
    await box.put(permiso.id, permiso);
  }

  Future<List<PermisoAcceso>> getPermisosAcceso() async {
    final box = Hive.box<PermisoAcceso>('permisos');
    return box.values.toList();
  }
}
