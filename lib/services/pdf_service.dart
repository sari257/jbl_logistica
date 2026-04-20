import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import '../models/equipo.dart';
import '../models/supervisor.dart';

class PdfService {
  // --- MAPA DE COORDENADAS (AJUSTE FINO AQUÍ) ---
  static const double _dateTop = 132.0;
  static const double _dateLeft = 460.0;
  
  static const double _nameTop = 185.0;
  static const double _nameLeft = 130.0;
  
  static const double _fichaTop = 185.0;
  static const double _fichaLeft = 450.0;
  
  static const double _destinoTop = 215.0;
  static const double _destinoLeft = 130.0;
  
  static const double _tableStartTop = 312.0;
  static const double _tableLeft = 100.0;
  static const double _rowHeight = 18.5;
  
  static const double _signatureTop = 680.0;
  static const double _signatureLeft = 150.0;

  /// Función principal para generar el PDF lleno
  static Future<pw.Document> _generarDocumentoLleno({
    required Supervisor supervisor,
    required List<Equipo> equipos,
    required String destino,
    required String ficha,
    required String solicitante,
  }) async {
    final pdf = pw.Document();

    // 1. Cargar y rasterizar plantilla
    final ByteData data = await rootBundle.load('assets/pdfs/formato_permiso.pdf');
    final Uint8List bytes = data.buffer.asUint8List();
    
    pw.ImageProvider? template;
    await for (var page in Printing.raster(bytes, pages: [0], dpi: 300)) {
      template = pw.MemoryImage(await page.toPng());
      break;
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.letter,
        margin: pw.EdgeInsets.zero,
        build: (pw.Context context) {
          return pw.Stack(
            children: [
              if (template != null)
                pw.FullPage(ignoreMargins: true, child: pw.Image(template, fit: pw.BoxFit.fill)),

              // Fecha
              _txt('${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}', _dateTop, _dateLeft),

              // Datos Personales
              _txt(solicitante.isEmpty ? supervisor.nombre : solicitante, _nameTop, _nameLeft),
              _txt(ficha.isEmpty ? supervisor.ine : ficha, _fichaTop, _fichaLeft),

              // Destino y Supervisor
              _txt('SUP: ${supervisor.nombre} | DEST: $destino'.toUpperCase(), _destinoTop, _destinoLeft, size: 8),

              // Tabla de Equipos
              ...List.generate(equipos.length, (index) {
                if (index >= 15) return pw.SizedBox();
                final e = equipos[index];
                final desc = '${e.marca} ${e.modelo} - ${e.serie} - OK'.toUpperCase();
                return _txt(desc, _tableStartTop + (index * _rowHeight), _tableLeft, size: 7.5);
              }),

              // Firma
              _txt(solicitante.toUpperCase(), _signatureTop, _signatureLeft, size: 8, bold: true),
            ],
          );
        },
      ),
    );
    return pdf;
  }

  /// Helper para posicionar texto
  static pw.Widget _txt(String text, double top, double left, {double size = 9, bool bold = false}) {
    return pw.Positioned(
      top: top,
      left: left,
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: size, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal),
      ),
    );
  }

  static Future<Uint8List> obtenerBytesFormatoLleno({
    required Supervisor supervisor,
    required List<Equipo> equipos,
    required String destino,
    required String ficha,
    required String solicitante,
  }) async {
    final doc = await _generarDocumentoLleno(
      supervisor: supervisor,
      equipos: equipos,
      destino: destino,
      ficha: ficha,
      solicitante: solicitante,
    );
    return doc.save();
  }

  // --- ACCIONES PÚBLICAS ---

  static Future<void> imprimirFormatoLleno({
    required Supervisor supervisor,
    required List<Equipo> equipos,
    required String destino,
    required String ficha,
    required String solicitante,
  }) async {
    final doc = await _generarDocumentoLleno(
      supervisor: supervisor, equipos: equipos, destino: destino, ficha: ficha, solicitante: solicitante
    );
    await Printing.layoutPdf(onLayout: (format) async => doc.save(), name: 'Formato_Pemex_Llenado.pdf');
  }

  static Future<String> guardarFormatoLleno({
    required Supervisor supervisor,
    required List<Equipo> equipos,
    required String destino,
    required String ficha,
    required String solicitante,
  }) async {
    final doc = await _generarDocumentoLleno(
      supervisor: supervisor, equipos: equipos, destino: destino, ficha: ficha, solicitante: solicitante
    );
    final bytes = await doc.save();
    final dir = Platform.isAndroid ? '/storage/emulated/0/Download' : (await getApplicationDocumentsDirectory()).path;
    final file = File('$dir/Permiso_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(bytes);
    return file.path;
  }
}
