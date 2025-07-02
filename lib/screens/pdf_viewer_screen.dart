import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

class PdfViewerScreen extends StatelessWidget {
  final String filePath;

  const PdfViewerScreen({super.key, required this.filePath});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: File(filePath).exists(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(title: Text('Cargando...')),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData || !snapshot.data!) {
          return Scaffold(
            appBar: AppBar(title: Text('Archivo no encontrado')),
            body: Center(child: Text('❌ No se pudo abrir el archivo PDF')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Vista previa del RIDE'),
            actions: [
              IconButton(
                icon: Icon(Icons.share),
                onPressed: () async {
                  final box = context.findRenderObject() as RenderBox?;
                  await Share.shareXFiles(
                    [XFile(filePath)],
                    text: 'Te comparto el RIDE de la factura',
                    sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
                  );
                },
              ),
            ],
          ),
          body: PDFView(
            filePath: filePath,
            autoSpacing: true,
            enableSwipe: true,
            swipeHorizontal: false,
            pageSnap: true,
            fitPolicy: FitPolicy.BOTH,
            nightMode: false,
          ),
        );
      },
    );
  }
}
