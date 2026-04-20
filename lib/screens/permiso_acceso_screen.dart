import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:uuid/uuid.dart';
import '../models/equipo.dart';
import '../models/supervisor.dart';
import '../models/permiso_acceso.dart';
import '../providers/equipo_provider.dart';
import '../providers/supervisor_provider.dart';
import '../services/pdf_service.dart';
import '../services/database_service.dart';
import 'visualizar_formato_screen.dart';

class PermisoAccesoScreen extends ConsumerStatefulWidget {
  const PermisoAccesoScreen({super.key});

  @override
  ConsumerState<PermisoAccesoScreen> createState() => _PermisoAccesoScreenState();
}

class _PermisoAccesoScreenState extends ConsumerState<PermisoAccesoScreen> {
  Supervisor? _supervisorSeleccionado;
  final TextEditingController _destinoController = TextEditingController();
  final TextEditingController _nombreSolicitanteController = TextEditingController();
  final TextEditingController _fichaController = TextEditingController();
  final Set<String> _equiposSeleccionadosIds = {};
  bool _isInitialized = false;

  // Colores Institucionales
  final Color navyBlue = const Color(0xFF002344);
  final Color maroon = const Color(0xFF6B0F1A);
  final Color lightGrey = const Color(0xFFF5F7FA);

  @override
  void dispose() {
    _destinoController.dispose();
    _nombreSolicitanteController.dispose();
    _fichaController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final seleccionadosDeInventario = ref.read(seleccionEquiposProvider);
      _equiposSeleccionadosIds.addAll(seleccionadosDeInventario);
      _isInitialized = true;
    }
  }

  void _mostrarDialogoNuevoSupervisor() {
    final nombreController = TextEditingController();
    final rfcController = TextEditingController();
    final cargoController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar Nuevo Supervisor'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombreController,
              decoration: const InputDecoration(labelText: 'Nombre Completo'),
            ),
            TextField(
              controller: rfcController,
              decoration: const InputDecoration(labelText: 'RFC / Ficha'),
            ),
            TextField(
              controller: cargoController,
              decoration: const InputDecoration(labelText: 'Cargo / Departamento'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nombreController.text.isNotEmpty && rfcController.text.isNotEmpty) {
                final nuevo = Supervisor(
                  id: const Uuid().v4(),
                  nombre: nombreController.text,
                  cargo: cargoController.text.isEmpty ? 'Supervisor' : cargoController.text,
                  fotoCredencialPath: '',
                  ine: rfcController.text,
                );
                
                await DatabaseService().insertSupervisor(nuevo);
                if (mounted) {
                  setState(() {
                    _supervisorSeleccionado = nuevo;
                  });
                  Navigator.pop(context);
                }
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  bool _validarFormulario() {
    if (_supervisorSeleccionado == null) {
      _showError('Por favor, selecciona un Supervisor');
      return false;
    }
    if (_destinoController.text.isEmpty) {
      _showError('Por favor, ingresa el Nombre del Solicitante o Ficha');
      return false;
    }
    if (_equiposSeleccionadosIds.isEmpty) {
      _showError('Debes seleccionar al menos un equipo');
      return false;
    }
    return true;
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: maroon));
  }

  List<Equipo> _obtenerEquiposFiltrados(List<Equipo> todosLosEquipos) {
    return todosLosEquipos.where((e) => _equiposSeleccionadosIds.contains(e.id)).toList();
  }

  void _generarEImprimirPDF(List<Equipo> todosLosEquipos) async {
    if (!_validarFormulario()) return;
    try {
      await PdfService.imprimirFormatoLleno(
        supervisor: _supervisorSeleccionado!,
        equipos: _obtenerEquiposFiltrados(todosLosEquipos),
        destino: _destinoController.text,
        ficha: _fichaController.text,
        solicitante: _nombreSolicitanteController.text,
      );
    } catch (e) {
      if (mounted) _showError('Error al generar PDF: $e');
    }
  }

  void _guardarPDFDirecto(List<Equipo> todosLosEquipos) async {
    if (!_validarFormulario()) return;

    // Mostrar indicador de carga
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final String permisoId = const Uuid().v4();
      String? rutaFinal;
      Uint8List? pdfBytes;

      // 1. Generar los bytes del PDF
      pdfBytes = await PdfService.obtenerBytesFormatoLleno(
        supervisor: _supervisorSeleccionado!,
        equipos: _obtenerEquiposFiltrados(todosLosEquipos),
        destino: _destinoController.text,
        ficha: _fichaController.text,
        solicitante: _nombreSolicitanteController.text,
      );

      // 2. Manejar según plataforma
      if (kIsWeb) {
        // En Web, usamos printing para disparar la descarga/previsualización
        await Printing.sharePdf(bytes: pdfBytes, filename: 'Permiso_$permisoId.pdf');
        rutaFinal = 'Descargado en Web';
      } else {
        // En Móvil, guardamos físicamente
        var status = await Permission.storage.status;
        if (!status.isGranted) status = await Permission.storage.request();

        if (status.isGranted || await Permission.manageExternalStorage.isGranted) {
          rutaFinal = await PdfService.guardarFormatoLleno(
            supervisor: _supervisorSeleccionado!,
            equipos: _obtenerEquiposFiltrados(todosLosEquipos),
            destino: _destinoController.text,
            ficha: _fichaController.text,
            solicitante: _nombreSolicitanteController.text,
          );
        } else {
          throw Exception('Permiso de almacenamiento denegado');
        }
      }

      // 3. Guardar en Base de Datos (Hive)
      final nuevoPermiso = PermisoAcceso(
        id: permisoId,
        equiposIds: _equiposSeleccionadosIds.toList(),
        supervisorId: _supervisorSeleccionado!.id,
        fechaSubida: DateTime.now(),
        destino: _destinoController.text,
        solicitante: _nombreSolicitanteController.text,
        ficha: _fichaController.text,
        pdfPath: rutaFinal,
      );

      await DatabaseService().insertPermisoAcceso(nuevoPermiso);

      // Quitar indicador de carga
      if (mounted) Navigator.pop(context);

      // 4. Éxito y Cierre de Ciclo
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Permiso guardado y PDF generado con éxito'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );

        // Limpiar formulario y regresar o redirigir
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            // Limpiar selección global si es necesario
            ref.read(seleccionEquiposProvider.notifier).state = {};
            Navigator.of(context).pop(); // Regresar a la pantalla anterior (Inventario/Home)
          }
        });
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Quitar loader
        _showError('Error en el proceso de guardado: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final equipos = ref.watch(equiposProvider);
    final equiposSeleccionados = _obtenerEquiposFiltrados(equipos);

    return Scaffold(
      backgroundColor: lightGrey,
      appBar: AppBar(
        backgroundColor: navyBlue,
        elevation: 0,
        toolbarHeight: 70,
        leadingWidth: 70,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(
            'assets/images/logo.png', // Ajustado a la ruta estándar
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.business, color: Colors.white, size: 40),
            height: 40,
          ),
        ),
        title: const Text(
          'SISTEMA DE LOGÍSTICA JBL',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1.2),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    bool isMobile = constraints.maxWidth < 700;
                    return Wrap(
                      spacing: 20,
                      runSpacing: 20,
                      children: [
                        // Sección Formulario (Izquierda)
                        SizedBox(
                          width: isMobile ? constraints.maxWidth : (constraints.maxWidth - 20) * 0.55,
                          child: _buildFormCard(),
                        ),
                        // Sección Equipos (Derecha)
                        SizedBox(
                          width: isMobile ? constraints.maxWidth : (constraints.maxWidth - 20) * 0.40,
                          child: _buildEquipmentsCard(equiposSeleccionados),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 40),
                _buildActionButtons(equipos),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Crear Nuevo Permiso', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: navyBlue)),
                TextButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VisualizarFormatoScreen())),
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: const Text('Ver Formato Oficial', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(foregroundColor: navyBlue),
                ),
              ],
            ),
            const Divider(height: 30),
            _buildLabel('Ficha'),
            _buildTextField(_fichaController, 'Ingrese número de ficha', Icons.badge),
            const SizedBox(height: 20),
            _buildLabel('Nombre del Solicitante'),
            _buildTextField(_nombreSolicitanteController, 'Ingrese nombre completo', Icons.person_outline),
            const SizedBox(height: 20),
            _buildLabel('Destino / Plataforma'),
            _buildTextField(_destinoController, 'Especifique el destino', Icons.location_on_outlined),
            const SizedBox(height: 20),
            _buildLabel('Supervisor Responsable'),
            _buildSupervisorDropdown(),
          ],
        ),
      ),
    );
  }

  Widget _buildEquipmentsCard(List<Equipo> seleccionados) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Artículos / Equipos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navyBlue)),
                IconButton(
                  onPressed: () {
                    // Aquí se podría navegar de vuelta al inventario para añadir más
                    Navigator.pop(context);
                  },
                  icon: Icon(Icons.add_circle, color: navyBlue, size: 30),
                  tooltip: 'Añadir Equipos',
                )
              ],
            ),
            const SizedBox(height: 15),
            if (seleccionados.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('No hay equipos seleccionados')))
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.85,
                ),
                itemCount: seleccionados.length,
                itemBuilder: (context, index) {
                  final e = seleccionados[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_getIconForEquipment(e.modelo), size: 40, color: navyBlue),
                        const SizedBox(height: 8),
                        Text(e.modelo, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        Text('S/N: ${e.serie}', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600, fontSize: 10)),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(List<Equipo> todosLosEquipos) {
    return Column(
      children: [
        _buildLargeActionButton(
          label: 'IMPRIMIR / COMPARTIR PDF',
          icon: Icons.print,
          color: navyBlue,
          onPressed: () => _generarEImprimirPDF(todosLosEquipos),
        ),
        const SizedBox(height: 15),
        _buildLargeActionButton(
          label: 'GUARDAR PERMISO',
          icon: Icons.save,
          color: maroon,
          onPressed: () => _guardarPDFDirecto(todosLosEquipos),
        ),
      ],
    );
  }

  Widget _buildLargeActionButton({required String label, required IconData icon, required Color color, required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          elevation: 5,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
              child: Icon(icon, size: 24),
            ),
            const SizedBox(width: 15),
            Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: navyBlue),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: navyBlue, width: 2)),
      ),
    );
  }

  Widget _buildSupervisorDropdown() {
    return ValueListenableBuilder(
      valueListenable: Hive.box<Supervisor>('supervisores').listenable(),
      builder: (context, Box<Supervisor> box, _) {
        final listado = box.values.toList();
        return Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<Supervisor>(
                decoration: InputDecoration(
                  hintText: 'Seleccionar Supervisor',
                  prefixIcon: Icon(Icons.security, color: navyBlue),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                ),
                value: listado.any((s) => s.id == _supervisorSeleccionado?.id) ? listado.firstWhere((s) => s.id == _supervisorSeleccionado?.id) : null,
                items: listado.map((sup) => DropdownMenuItem(value: sup, child: Text(sup.nombre))).toList(),
                onChanged: (val) => setState(() => _supervisorSeleccionado = val),
              ),
            ),
            const SizedBox(width: 10),
            IconButton.filled(
              onPressed: _mostrarDialogoNuevoSupervisor,
              icon: const Icon(Icons.add),
              style: IconButton.styleFrom(backgroundColor: navyBlue),
            ),
          ],
        );
      },
    );
  }

  IconData _getIconForEquipment(String? modelo) {
    switch (modelo?.toLowerCase()) {
      case 'laptop': return Icons.laptop;
      case 'usb': return Icons.usb;
      case 'monitor': return Icons.monitor;
      case 'mouse': return Icons.mouse;
      default: return Icons.devices_other;
    }
  }
}
