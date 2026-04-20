import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/supervisor.dart';
import '../services/database_service.dart';

final supervisoresProvider = NotifierProvider<SupervisoresNotifier, List<Supervisor>>(() {
  return SupervisoresNotifier();
});

class SupervisoresNotifier extends Notifier<List<Supervisor>> {
  @override
  List<Supervisor> build() {
    cargarSupervisores();
    return [];
  }

  final _dbService = DatabaseService();

  Future<void> cargarSupervisores() async {
    final supervisores = await _dbService.getSupervisores();
    state = supervisores;
  }

  Future<void> agregarSupervisor(Supervisor nuevoSupervisor) async {
    await _dbService.insertSupervisor(nuevoSupervisor);
    state = [...state, nuevoSupervisor];
  }

  Future<void> eliminarSupervisor(String id) async {
    await _dbService.deleteSupervisor(id);
    state = state.where((s) => s.id != id).toList();
  }
}