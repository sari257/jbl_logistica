import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/equipo.dart';
import '../services/database_service.dart';

// Provider para la consulta de búsqueda actual
final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(() {
  return SearchQueryNotifier();
});

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void updateQuery(String query) {
    state = query;
  }
}

// Provider que expone la lista de equipos filtrada
final equiposFiltradosProvider = Provider<List<Equipo>>((ref) {
  final equipos = ref.watch(equiposProvider);
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

  if (searchQuery.isEmpty) {
    return equipos;
  }

  return equipos.where((equipo) {
    return equipo.marca.toLowerCase().contains(searchQuery) ||
           equipo.serie.toLowerCase().contains(searchQuery) ||
           equipo.modelo.toLowerCase().contains(searchQuery);
  }).toList();
});

// Provider para manejar los IDs de los equipos seleccionados
final seleccionEquiposProvider = StateProvider<Set<String>>((ref) => {});

final equiposProvider = NotifierProvider<EquiposNotifier, List<Equipo>>(() {
  return EquiposNotifier();
});

class EquiposNotifier extends Notifier<List<Equipo>> {
  @override
  List<Equipo> build() {
    cargarEquipos();
    return [];
  }

  final _dbService = DatabaseService();

  Future<void> cargarEquipos() async {
    final equipos = await _dbService.getEquipos();
    state = equipos;
  }

  Future<void> agregarEquipo(Equipo nuevoEquipo) async {
    await _dbService.insertEquipo(nuevoEquipo);
    state = [...state, nuevoEquipo];
  }
}
