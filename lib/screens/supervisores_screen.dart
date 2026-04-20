import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/supervisor_provider.dart';
import '../models/supervisor.dart';

class SupervisoresScreen extends ConsumerWidget {
  const SupervisoresScreen({super.key});

  void _mostrarDialogoAgregar(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => _NuevoSupervisorDialog(ref: ref),
    );
  }

  void _confirmarEliminacion(BuildContext context, WidgetRef ref, Supervisor supervisor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Está seguro de eliminar a ${supervisor.nombre}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              ref.read(supervisoresProvider.notifier).eliminarSupervisor(supervisor.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Supervisor eliminado.')),
              );
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final supervisores = ref.watch(supervisoresProvider);

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: supervisores.isEmpty
              ? const Center(
                  child: Text(
                    'Aún no hay supervisores registrados.',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  itemCount: supervisores.length,
                  itemBuilder: (context, index) {
                    final superv = supervisores[index];
                    return Card(
                      color: Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                              child: Text(
                                superv.nombre.isNotEmpty ? superv.nombre[0].toUpperCase() : '?',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    superv.nombre,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    superv.cargo,
                                    style: const TextStyle(fontSize: 14, color: Colors.blueGrey),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _buildThumbnail('FOTO INE', superv.ineBytes, superv.ine),
                                      const SizedBox(width: 16),
                                      _buildThumbnail('FOTO PERMISO', superv.permisoBytes, superv.permiso),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.redAccent),
                              onPressed: () => _confirmarEliminacion(context, ref, superv),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarDialogoAgregar(context, ref),
        child: const Icon(Icons.person_add),
      ),
    );
  }

  Widget _buildThumbnail(String title, Uint8List? bytes, String path) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Container(
          width: 120,
          height: 160,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: _getImageWidget(bytes, path),
        ),
      ],
    );
  }

  Widget _getImageWidget(Uint8List? bytes, String path) {
    if (bytes != null && bytes.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(bytes, fit: BoxFit.cover),
      );
    } else if (!kIsWeb && path.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          File(path),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.grey),
        ),
      );
    } else {
      return const Icon(Icons.image_not_supported, color: Colors.grey, size: 40);
    }
  }
}

class _NuevoSupervisorDialog extends StatefulWidget {
  final WidgetRef ref;
  const _NuevoSupervisorDialog({required this.ref});

  @override
  State<_NuevoSupervisorDialog> createState() => _NuevoSupervisorDialogState();
}

class _NuevoSupervisorDialogState extends State<_NuevoSupervisorDialog> {
  final _nombreController = TextEditingController();
  final _cargoController = TextEditingController();
  
  // Soporte para Web y Mobile usando Bytes
  Uint8List? _bytesIne;
  Uint8List? _bytesPermiso;
  String _pathIne = '';
  String _pathPermiso = '';

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _nombreController.dispose();
    _cargoController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarImagen(bool esIne) async {
    try {
      final XFile? imagen = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024, // Optimizar tamaño para Hive
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (imagen != null) {
        final bytes = await imagen.readAsBytes();
        setState(() {
          if (esIne) {
            _bytesIne = bytes;
            _pathIne = kIsWeb ? '' : imagen.path;
          } else {
            _bytesPermiso = bytes;
            _pathPermiso = kIsWeb ? '' : imagen.path;
          }
        });
      }
    } catch (e) {
      debugPrint('Error al seleccionar imagen: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo Supervisor'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nombreController,
              decoration: const InputDecoration(labelText: 'Nombre Completo', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cargoController,
              decoration: const InputDecoration(labelText: 'Cargo', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            const Text('Documentos', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildBotonFoto('Añadir Foto INE', _bytesIne, () => _seleccionarImagen(true)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildBotonFoto('Añadir Foto Permiso', _bytesPermiso, () => _seleccionarImagen(false)),
                ),
              ],
            )
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_nombreController.text.isNotEmpty) {
              final nuevoSupervisor = Supervisor(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                nombre: _nombreController.text,
                cargo: _cargoController.text.isNotEmpty ? _cargoController.text : 'Supervisor',
                fotoCredencialPath: '',
                ine: _pathIne,
                permiso: _pathPermiso,
                ineBytes: _bytesIne,
                permisoBytes: _bytesPermiso,
              );
              widget.ref.read(supervisoresProvider.notifier).agregarSupervisor(nuevoSupervisor);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Supervisor añadido con éxito.')),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('El nombre es obligatorio.')),
              );
            }
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }

  Widget _buildBotonFoto(String label, Uint8List? bytes, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          border: Border.all(color: Colors.grey.shade400, width: 1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: bytes != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(bytes, fit: BoxFit.cover),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.camera_alt, color: Colors.grey),
                  const SizedBox(height: 4),
                  Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
      ),
    );
  }
}
