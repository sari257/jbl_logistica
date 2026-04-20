import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Necesario para TextInputFormatter
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart' as fp;

import '../models/equipo.dart';
import '../providers/equipo_provider.dart';

// Custom Formatter para convertir a mayúsculas
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

class RegistrarEquipoScreen extends ConsumerStatefulWidget {
  const RegistrarEquipoScreen({super.key});

  @override
  ConsumerState<RegistrarEquipoScreen> createState() => _RegistrarEquipoScreenState();
}

class _RegistrarEquipoScreenState extends ConsumerState<RegistrarEquipoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _marcaController = TextEditingController();
  final _modeloController = TextEditingController();
  final _serieController = TextEditingController();
  
  // Soporte para Web y Mobile usando Bytes
  Uint8List? _bytesEquipo;
  String _pathEquipo = '';

  final ImagePicker _picker = ImagePicker();

  Future<void> _seleccionarImagen(ImageSource source) async {
    try {
      final XFile? imagen = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (imagen != null) {
        final bytes = await imagen.readAsBytes();
        setState(() {
          _bytesEquipo = bytes;
          _pathEquipo = kIsWeb ? '' : imagen.path;
        });
      }
    } catch (e) {
      debugPrint('Error al seleccionar imagen: $e');
    }
  }

  Future<void> _seleccionarArchivo() async {
    try {
      final result = await fp.FilePicker.pickFiles(
        type: fp.FileType.image,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final bytes = result.files.single.bytes;
        if (bytes != null) {
          setState(() {
            _bytesEquipo = bytes;
            _pathEquipo = kIsWeb ? '' : (result.files.single.path ?? '');
          });
        }
      }
    } catch (e) {
      debugPrint('Error al seleccionar archivo: $e');
    }
  }

  void _guardarEquipo() {
    if (_formKey.currentState!.validate()) {
      if (_bytesEquipo == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor, toma o selecciona una foto del equipo.')),
        );
        return;
      }

      final nuevoEquipo = Equipo(
        id: DateTime.now().millisecondsSinceEpoch.toString(), // Generación ID simple
        marca: _marcaController.text,
        modelo: _modeloController.text,
        serie: _serieController.text,
        fotoPath: _pathEquipo,
        fotoBytes: _bytesEquipo,
      );

      ref.read(equiposProvider.notifier).agregarEquipo(nuevoEquipo);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Equipo registrado exitosamente.')),
      );
      Navigator.pop(context); // Volver al inventario
    }
  }

  @override
  void dispose() {
    _marcaController.dispose();
    _modeloController.dispose();
    _serieController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Nuevo Equipo'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Sección de Foto
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          builder: (ctx) => SafeArea(
                            child: Wrap(
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.camera_alt),
                                  title: const Text('Tomar Foto'),
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    _seleccionarImagen(ImageSource.camera);
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.photo_library),
                                  title: const Text('Elegir de Galería'),
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    _seleccionarImagen(ImageSource.gallery);
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.folder),
                                  title: const Text('Explorar Archivos'),
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    _seleccionarArchivo();
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Theme.of(context).primaryColor, width: 2),
                        ),
                        child: _bytesEquipo != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.memory(_bytesEquipo!, fit: BoxFit.cover),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.camera_alt, size: 40, color: Colors.grey),
                                  SizedBox(height: 8),
                                  Text('Añadir Foto', style: TextStyle(color: Colors.grey)),
                                ],
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Formulario de Texto
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _marcaController,
                          decoration: const InputDecoration(labelText: 'Marca', border: OutlineInputBorder()),
                          validator: (value) => value == null || value.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _modeloController,
                          decoration: const InputDecoration(labelText: 'Modelo', border: OutlineInputBorder()),
                          validator: (value) => value == null || value.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Validación estricta del Número de Serie
                  TextFormField(
                    controller: _serieController,
                    inputFormatters: [UpperCaseTextFormatter()], // Forzar mayúsculas en la entrada
                    decoration: InputDecoration(
                      labelText: 'Número de Serie (S/N)',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.qr_code),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.2),
                    ),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return '¡El número de serie es crítico y obligatorio!';
                      }
                      if (value.trim().length < 4) {
                         return 'El número de serie debe tener al menos 4 caracteres';
                      }
                      return null; // Válido
                    },
                  ),
                  const SizedBox(height: 32),

                  // Botón Guardar centrado y con ancho controlado
                  Center(
                    child: SizedBox(
                      width: 250,
                      child: ElevatedButton.icon(
                        onPressed: _guardarEquipo,
                        icon: const Icon(Icons.save),
                        label: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.0),
                          child: Text('GUARDAR EQUIPO', style: TextStyle(fontSize: 16)),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
