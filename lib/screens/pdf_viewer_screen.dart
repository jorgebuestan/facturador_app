import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:share_plus/share_plus.dart';

class PdfViewerScreen extends StatefulWidget {
  final String filePath;
  const PdfViewerScreen({super.key, required this.filePath});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  PdfControllerPinch? _controller;
  bool _exists = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final ok = await File(widget.filePath).exists();
    if (!mounted) return;
    if (ok) {
      _controller = PdfControllerPinch(
        document: PdfDocument.openFile(widget.filePath),
      );
    }
    setState(() => _exists = ok);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Cargando
    if (_controller == null && _exists) {
      return  Scaffold(
        appBar: AppBar(title: Text('Cargando...')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Archivo no existe
    if (!_exists) {
      return  Scaffold(
        appBar: AppBar(title: Text('Archivo no encontrado')),
        body: Center(child: Text('❌ No se pudo abrir el archivo PDF')),
      );
    }

    // PDF listo
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vista previa del RIDE'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () async {
              final box = context.findRenderObject() as RenderBox?;
              await Share.shareXFiles(
                [XFile(widget.filePath)],
                text: 'Te comparto el RIDE de la factura',
                sharePositionOrigin:
                    box!.localToGlobal(Offset.zero) & box.size,
              );
            },
          ),
        ],
      ),
      // Con pellizco/zoom fluido
      body: PdfViewPinch(
        controller: _controller!,
        onDocumentLoaded: (doc) {
          // opcional: Snackbar, setState, etc.
        },
        onPageChanged: (page) {
          // opcional: track de página
        },
      ),
    );
  }
}
