import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

class VisualizarFormatoScreen extends StatelessWidget {
  const VisualizarFormatoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF002344), // navyBlue
        title: const Text(
          'Formato Oficial Pemex 2026',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: PdfViewer.asset(
        'assets/pdfs/formato_permiso.pdf',
        // Configuraciones adicionales para una visualización profesional
        params: const PdfViewerParams(
          enableTextSelection: true,
          maxScale: 3.0,
        ),
      ),
    );
  }
}
