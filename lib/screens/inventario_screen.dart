import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/equipo_provider.dart';
import 'registrar_equipo_screen.dart';
import 'permiso_acceso_screen.dart';

class InventarioScreen extends ConsumerWidget {
  const InventarioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventarioTotal = ref.watch(equiposProvider);
    final equiposFiltrados = ref.watch(equiposFiltradosProvider);
    final seleccionados = ref.watch(seleccionEquiposProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            children: [
              // Barra de Búsqueda Centrada
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Buscar por S/N, modelo, marca...',
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF000080)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30.0),
                        borderSide: const BorderSide(color: Color(0xFF000080)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30.0),
                        borderSide: const BorderSide(color: Color(0xFF000080), width: 2),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    onChanged: (value) {
                      ref.read(searchQueryProvider.notifier).updateQuery(value);
                    },
                  ),
                ),
              ),
              
              // Contenido Principal (Grid + Panel)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final bool isSmallScreen = constraints.maxWidth < 700;
                      
                      final gridContent = inventarioTotal.isEmpty
                          ? const Center(
                              child: Text(
                                'No hay equipos registrados.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                            )
                          : equiposFiltrados.isEmpty
                              ? const Center(
                                  child: Text(
                                    'No se encontraron resultados.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 16, color: Colors.grey),
                                  ),
                                )
                              : GridView.builder(
                                  padding: const EdgeInsets.only(bottom: 80),
                                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 200,
                                    childAspectRatio: 0.7,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                  ),
                                  itemCount: equiposFiltrados.length,
                                  itemBuilder: (context, index) {
                                    final equipo = equiposFiltrados[index];
                                    final isSelected = seleccionados.contains(equipo.id);

                                    return GestureDetector(
                                      onTap: () {
                                        final current = ref.read(seleccionEquiposProvider);
                                        final updated = Set<String>.from(current);
                                        if (isSelected) {
                                          updated.remove(equipo.id);
                                        } else {
                                          updated.add(equipo.id);
                                        }
                                        ref.read(seleccionEquiposProvider.notifier).state = updated;
                                      },
                                      child: Card(
                                        color: Colors.white,
                                        elevation: isSelected ? 8 : 4,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          side: isSelected 
                                            ? const BorderSide(color: Color(0xFF000080), width: 2)
                                            : BorderSide.none,
                                        ),
                                        child: Stack(
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.stretch,
                                              children: [
                                                Expanded(
                                                  flex: 7,
                                                  child: _buildFotoEquipo(equipo.fotoBytes, equipo.fotoPath),
                                                ),
                                                Expanded(
                                                  flex: 3,
                                                  child: Padding(
                                                    padding: const EdgeInsets.all(8.0),
                                                    child: Column(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        Text(
                                                          '${equipo.marca} ${equipo.modelo}',
                                                          textAlign: TextAlign.center,
                                                          maxLines: 2,
                                                          overflow: TextOverflow.ellipsis,
                                                          style: const TextStyle(
                                                            fontWeight: FontWeight.bold, 
                                                            fontSize: 11, 
                                                            color: Color(0xFF000080)
                                                          ),
                                                        ),
                                                        const SizedBox(height: 2),
                                                        Text(
                                                          'S/N: ${equipo.serie}',
                                                          textAlign: TextAlign.center,
                                                          maxLines: 1,
                                                          overflow: TextOverflow.ellipsis,
                                                          style: TextStyle(fontSize: 9, color: Colors.grey[700]),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            if (isSelected)
                                              const Positioned(
                                                top: 8,
                                                right: 8,
                                                child: CircleAvatar(
                                                  radius: 12,
                                                  backgroundColor: Color(0xFF000080),
                                                  child: Icon(Icons.check, size: 16, color: Colors.white),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );

                      if (isSmallScreen) {
                        return Column(
                          children: [
                            _buildPanelPDF(context, ref, seleccionados.length),
                            const SizedBox(height: 24),
                            Expanded(child: gridContent),
                          ],
                        );
                      } else {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: gridContent),
                            const SizedBox(width: 24),
                            SizedBox(width: 250, child: _buildPanelPDF(context, ref, seleccionados.length)),
                          ],
                        );
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RegistrarEquipoScreen()),
          );
        },
        icon: const Icon(Icons.add_a_photo),
        backgroundColor: const Color(0xFF000080),
        foregroundColor: Colors.white,
        label: const Text('Registrar'),
      ),
    );
  }

  Widget _buildPanelPDF(BuildContext context, WidgetRef ref, int count) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF000080), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Gestión de Permisos PDF',
            style: TextStyle(color: Color(0xFF000080), fontWeight: FontWeight.bold, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          if (count > 0) ...[
            const SizedBox(height: 8),
            Chip(
              label: Text('$count seleccionados', style: const TextStyle(fontSize: 12, color: Colors.white)),
              backgroundColor: const Color(0xFF000080),
              onDeleted: () {
                ref.read(seleccionEquiposProvider.notifier).state = {};
              },
              deleteIconColor: Colors.white,
            ),
          ],
          const SizedBox(height: 16),
          _pdfButton(context, 'Ver Permiso', Icons.visibility, () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Función Ver Permiso en desarrollo')));
          }),
          const SizedBox(height: 8),
          _pdfButton(context, 'Crear Nuevo Permiso', Icons.picture_as_pdf, () {
            if (count == 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Selecciona al menos un equipo del inventario')),
              );
              return;
            }
            // Navegar a la pantalla de permisos
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PermisoAccesoScreen()),
            );
          }),
          const SizedBox(height: 8),
          _pdfButton(context, 'Editar Permiso', Icons.edit_document, () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Función Editar Permiso en desarrollo')));
          }),
        ],
      ),
    );
  }

  Widget _pdfButton(BuildContext context, String label, IconData icon, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF000080),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        icon: Icon(icon, size: 18),
        label: Text(label, style: const TextStyle(fontSize: 12)),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildFotoEquipo(Uint8List? bytes, String fotoUrl) {
    if (bytes != null && bytes.isNotEmpty) {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        child: Image.memory(
          bytes,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        ),
      );
    } else if (!kIsWeb && fotoUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        child: Image.file(
          File(fotoUrl),
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, error, stackTrace) => Container(
            color: Colors.grey.shade200,
            child: const Icon(Icons.broken_image, color: Colors.grey, size: 40),
          ),
        ),
      );
    }
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: const Icon(Icons.image_not_supported, color: Colors.grey, size: 40),
    );
  }
}
